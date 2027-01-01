import 'dart:async';

import 'package:http/http.dart' show ClientException;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/city.dart';
import '../state/models.dart';
import 'services.dart';

/// Set by `--dart-define-from-file=config/app.json`. Public values only: the
/// secret key must never be here.
abstract final class Env {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const key = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  static const _customer = String.fromEnvironment('DEMO_CUSTOMER_EMAIL');
  static const _owner = String.fromEnvironment('DEMO_OWNER_EMAIL');
  static const _password = String.fromEnvironment('DEMO_PASSWORD');
  static bool get configured => url.isNotEmpty && key.isNotEmpty;
  static DemoLogin? get demo => _password.isEmpty ? null : const DemoLogin(customerEmail: _customer, ownerEmail: _owner, password: _password);
}

Future<AraServices> connectSupabase() async {
  await Supabase.initialize(url: Env.url, publishableKey: Env.key);
  final db = Supabase.instance.client;
  return AraServices(auth: _Auth(db), catalogue: _Catalogue(db), orders: _Orders(db), business: _Business(db), demo: Env.demo);
}

/// Runs a request and turns every kind of error into an [AraFailure].
Future<T> _ask<T>(Future<T> Function() request) async {
  try {
    return await request().timeout(const Duration(seconds: 15));
  } on AraFailure {
    rethrow;
  } on AuthRetryableFetchException {
    throw const AraFailure(AraProblem.offline);
  } on AuthException catch (e) {
    throw AraFailure(switch (e.code) {
      'invalid_credentials' => AraProblem.wrongPassword,
      'user_already_exists' || 'email_exists' => AraProblem.emailTaken,
      'weak_password' => AraProblem.weakPassword,
      'email_address_invalid' || 'validation_failed' => AraProblem.badEmail,
      'email_not_confirmed' => AraProblem.confirmEmail,
      'over_email_send_rate_limit' || 'over_request_rate_limit' => AraProblem.tooMany,
      'session_expired' || 'session_not_found' || 'refresh_token_not_found' => AraProblem.signedOut,
      _ => AraProblem.other,
    });
  } on PostgrestException catch (e) {
    throw AraFailure(switch (e.message) {
      'price_changed' => AraProblem.priceChanged,
      'sold_out' => AraProblem.soldOut,
      'address_needed' => AraProblem.addressNeeded,
      'too_many_orders' => AraProblem.tooMany,
      'demo_locked' => AraProblem.demoLocked,
      'not_signed_in' => AraProblem.signedOut,
      'bad_status_change' => AraProblem.statusMoved,
      'cannot_return' => AraProblem.cannotReturn,
      _ => AraProblem.other,
    });
  } on ClientException {
    throw const AraFailure(AraProblem.offline);
  } on TimeoutException {
    throw const AraFailure(AraProblem.offline);
  } on Exception catch (e) {
    // dart:io's SocketException can't be named here, because the web has no dart:io.
    throw AraFailure('$e'.contains('SocketException') ? AraProblem.offline : AraProblem.other);
  }
}

class _Auth implements AuthService {
  _Auth(this._db);
  final SupabaseClient _db;

  @override
  Future<Account?> load() async {
    final user = _db.auth.currentUser;
    if (user == null) return null;
    return _ask(() async {
      final r = await _db.from('profiles').select('id,full_name,phone,address,landmark,role,is_demo').eq('id', user.id).maybeSingle();
      if (r == null) throw const AraFailure(AraProblem.signedOut);
      return Account(
        id: r['id'] as String,
        name: r['full_name'] as String,
        phone: r['phone'] as String,
        address: r['address'] as String,
        landmark: r['landmark'] as String,
        isOwner: r['role'] == 'owner',
        isDemo: r['is_demo'] as bool,
      );
    });
  }

  @override
  Stream<bool> get signedInChanges => _db.auth.onAuthStateChange
      .where((s) => s.event == AuthChangeEvent.signedIn || s.event == AuthChangeEvent.signedOut)
      .map((s) => s.session != null)
      .handleError((Object _) {});

  @override
  Future<void> signIn(String email, String password) => _ask(() => _db.auth.signInWithPassword(email: email, password: password));

  @override
  Future<bool> signUp({required String name, required String email, required String password}) =>
      _ask(() async => (await _db.auth.signUp(email: email, password: password, data: {'full_name': name})).session != null);

  // Local only: the demo accounts are shared, so signing out here must not sign out other visitors.
  @override
  Future<void> signOut() => _ask(() => _db.auth.signOut(scope: SignOutScope.local));

  @override
  Future<void> saveDetails({required String phone, required String address, required String landmark}) => _ask(() async {
        final rows = await _db
            .from('profiles')
            .update({'phone': phone, 'address': address, 'landmark': landmark})
            .eq('id', _db.auth.currentUser!.id)
            .select('id');
        if (rows.isEmpty) throw const AraFailure(AraProblem.demoLocked);
      });

  @override
  Future<void> deleteAccount() => _ask(() async {
        await _db.rpc<void>('delete_account');
        await _db.auth.signOut(scope: SignOutScope.local);
      });
}

class _Catalogue implements CatalogueService {
  _Catalogue(this._db);
  final SupabaseClient _db;

  @override
  Future<List<StockItem>> load() => _ask(() async {
        final rows = await _db.from('items').select('id,price_lagos,price_accra,price_nairobi,available').order('sort');
        return [
          for (final r in rows)
            StockItem(
              id: r['id'] as String,
              prices: {for (final c in City.values) c: r['price_${c.name}'] as int},
              available: r['available'] as bool,
            ),
        ];
      });
}

const _orderColumns = 'id,number,customer_name,customer_phone,city,status,total,credit,delivery_fee,wrap_fee,slot,address,landmark,rider_note,gift,payment_method,'
    'created_at,delivered_at,return_requested_at,order_items(item_id,name,quantity,unit_price)';

Order _order(Map<String, dynamic> r) {
  final city = City.values.byName(r['city'] as String);
  final gift = r['gift'] as Map<String, dynamic>?;
  DateTime? at(String k) => r[k] == null ? null : DateTime.parse(r[k] as String).toLocal();
  return Order.live(
    rowId: r['id'] as String,
    number: r['number'] as int,
    city: city,
    stage: switch (r['status']) {
      'packed' => OrderStage.packed,
      'with_rider' => OrderStage.withRider,
      'delivered' => OrderStage.delivered,
      _ => OrderStage.confirmed,
    },
    total: r['total'] as int,
    credit: r['credit'] as int,
    deliveryFee: r['delivery_fee'] as int,
    wrapFee: r['wrap_fee'] as int,
    slot: DeliverySlot.values.byName(r['slot'] as String),
    handOverCode: r['hand_over_code'] as String? ?? '',
    placedAt: at('created_at')!,
    deliveredAt: at('delivered_at'),
    returnBooked: r['return_requested_at'] != null,
    lines: [
      for (final i in (r['order_items'] as List).cast<Map<String, dynamic>>())
        OrderLine(itemId: i['item_id'] as String, name: i['name'] as String, qty: i['quantity'] as int, unitPrice: i['unit_price'] as int),
    ],
    customer: OrderCustomer(
      name: r['customer_name'] as String,
      phone: r['customer_phone'] as String,
      address: r['address'] as String,
      landmark: r['landmark'] as String,
      riderNote: r['rider_note'] as String,
      payment: r['payment_method'] as String,
      giftWrap: gift?['wrap'] as String?,
      giftNote: gift?['note'] as String? ?? '',
    ),
  );
}

/// Asks again when the orders table changes. RLS decides whose changes arrive.
Stream<void> _orderChanges(SupabaseClient db, String name, {String? customerId}) {
  RealtimeChannel? channel;
  late final StreamController<void> out;
  out = StreamController<void>(
    onListen: () {
      channel = db.channel(name)
        ..onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'orders',
          filter: customerId == null ? null : PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'customer_id', value: customerId),
          callback: (_) {
            if (!out.isClosed) out.add(null);
          },
        )
        ..subscribe();
    },
    onCancel: () async {
      final c = channel;
      if (c != null) await db.removeChannel(c);
    },
  );
  return out.stream;
}

class _Orders implements OrderService {
  _Orders(this._db);
  final SupabaseClient _db;

  String get _me => _db.auth.currentUser?.id ?? (throw const AraFailure(AraProblem.signedOut));

  @override
  Future<List<Order>> mine() => _ask(() async {
        final rows = await _db.from('orders').select('hand_over_code,$_orderColumns').eq('customer_id', _me).order('created_at', ascending: false).limit(50);
        return rows.map(_order).toList();
      });

  @override
  Future<List<SampleCredit>> credits() => _ask(() async {
        final rows = await _db
            .from('sample_credits')
            .select('scent_id,label,expires_at,orders!sample_credits_from_order_id_fkey(number)')
            .eq('customer_id', _me)
            .isFilter('used_order_id', null)
            .gt('expires_at', DateTime.now().toUtc().toIso8601String());
        return [
          for (final r in rows)
            SampleCredit(
              label: r['label'] as String,
              scentId: r['scent_id'] as String?,
              expires: DateTime.parse(r['expires_at'] as String).toLocal(),
              from: 'ÀRÀ-${(r['orders'] as Map<String, dynamic>)['number']}',
            ),
        ];
      });

  @override
  Future<String> place(OrderDraft d) => _ask(() async => await _db.rpc<String>('place_order', params: {
        'p_client_ref': d.clientRef,
        'p_city': d.city.name,
        'p_lines': [
          for (final l in d.lines) {'item_id': l.itemId, 'quantity': l.qty, 'picks': l.picks},
        ],
        'p_slot': d.slot.name,
        'p_address': d.address,
        'p_landmark': d.landmark,
        'p_rider_note': d.riderNote,
        'p_gift': d.gift == null ? null : {'wrap': d.gift!.wrap.name, 'note': d.gift!.note, 'hide_prices': d.gift!.hidePrices},
        'p_payment_method': d.payment,
        'p_expected_total': d.expectedTotal,
      }));

  @override
  Future<void> requestReturn(String rowId, String reason) =>
      _ask(() => _db.rpc<void>('request_return', params: {'p_order_id': rowId, 'p_reason': reason}));

  @override
  Stream<void> changes() => _orderChanges(_db, 'my-orders', customerId: _me);
}

class _Business implements BusinessService {
  _Business(this._db);
  final SupabaseClient _db;

  @override
  Future<List<Order>> all() => _ask(() async {
        final rows = await _db.from('orders').select(_orderColumns).order('created_at', ascending: false).limit(100);
        return rows.map(_order).toList();
      });

  @override
  Future<void> moveTo(String rowId, OrderStage stage) => _ask(() async {
        final rows = await _db.from('orders').update({'status': stage == OrderStage.withRider ? 'with_rider' : stage.name}).eq('id', rowId).select('id');
        if (rows.isEmpty) throw const AraFailure(AraProblem.other);
      });

  @override
  Stream<void> changes() => _orderChanges(_db, 'business-orders');
}
