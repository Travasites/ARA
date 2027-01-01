import 'dart:async';

import 'package:ara_app/data/city.dart';
import 'package:ara_app/services/local_store.dart';
import 'package:ara_app/services/services.dart';
import 'package:ara_app/state/app_state.dart';

/// A back end in memory, with switches for the ways the real one can fail.
class FakeBackend implements AuthService, OrderService, BusinessService {
  final Map<String, (String password, Account account)> people = {
    'ann@example.com': ('password1', const Account(id: 'ann', name: 'Ann Bello', phone: '1', address: '1 Test Street, Lagos', landmark: '', isOwner: false, isDemo: false)),
    'ben@example.com': ('password2', const Account(id: 'ben', name: 'Ben', phone: '', address: '', landmark: '', isOwner: false, isDemo: false)),
    'demo@example.com': ('demo-pass', const Account(id: 'demo', name: 'Tolu A.', phone: '', address: 'Sample', landmark: '', isOwner: false, isDemo: true)),
    'owner@example.com': ('demo-pass', const Account(id: 'owner', name: 'Maison owner', phone: '', address: '', landmark: '', isOwner: true, isDemo: true)),
  };
  final List<(String customer, Order order)> table = [];
  final Set<String> refs = {};
  final _changed = StreamController<void>.broadcast(sync: true);
  final _session = StreamController<bool>.broadcast();
  Account? signedIn;
  bool offline = false;
  bool broken = false;
  bool confirmEmail = false;
  AraProblem? refuseOrder;

  /// The order is saved but the answer is lost, once.
  bool loseAnswer = false;
  Set<String> soldOut = {};
  Map<City, int> eko50 = {City.lagos: 145000, City.accra: 1350, City.nairobi: 12500};
  Duration delay = Duration.zero;

  AraServices get services => AraServices(
        auth: this,
        catalogue: FakeCatalogue(this),
        orders: this,
        business: this,
        demo: const DemoLogin(customerEmail: 'demo@example.com', ownerEmail: 'owner@example.com', password: 'demo-pass'),
      );

  Future<void> _go() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (offline) throw const AraFailure(AraProblem.offline);
    if (broken) throw const AraFailure(AraProblem.other);
  }

  @override
  Future<Account?> load() async {
    if (signedIn == null) return null;
    await _go();
    return signedIn;
  }

  @override
  Stream<bool> get signedInChanges => _session.stream;

  @override
  Future<void> signIn(String email, String password) async {
    await _go();
    final p = people[email];
    if (p == null || p.$1 != password) throw const AraFailure(AraProblem.wrongPassword);
    signedIn = p.$2;
  }

  @override
  Future<bool> signUp({required String name, required String email, required String password}) async {
    await _go();
    if (people.containsKey(email)) throw const AraFailure(AraProblem.emailTaken);
    final a = Account(id: email, name: name, phone: '', address: '', landmark: '', isOwner: false, isDemo: false);
    people[email] = (password, a);
    if (confirmEmail) return false;
    signedIn = a;
    return true;
  }

  @override
  Future<void> signOut() async {
    signedIn = null;
    _session.add(false);
  }

  @override
  Future<void> saveDetails({required String phone, required String address, required String landmark}) async {
    await _go();
    signedIn = signedIn!.withDetails(phone: phone, address: address, landmark: landmark);
  }

  @override
  Future<void> deleteAccount() async {
    await _go();
    if (signedIn!.isDemo) throw const AraFailure(AraProblem.demoLocked);
    signedIn = null;
  }

  @override
  Future<List<Order>> mine() async {
    await _go();
    return [for (final (who, o) in table.reversed) if (who == signedIn?.id) o];
  }

  @override
  Future<List<SampleCredit>> credits() async {
    await _go();
    return const [];
  }

  void add(String customer, String name, {OrderStage stage = OrderStage.confirmed, String? summary, int total = 145000}) {
    final n = 10482 + table.length;
    table.add((
      customer,
      Order.live(
        rowId: 'row-$n',
        number: n,
        city: City.lagos,
        stage: stage,
        total: total,
        slot: DeliverySlot.fastest,
        handOverCode: '1234',
        placedAt: DateTime.now(),
        deliveredAt: stage == OrderStage.delivered ? DateTime.now() : null,
        lines: [OrderLine(itemId: 'eko-50', name: summary ?? 'Èkó Dusk 50 ml', qty: 1, unitPrice: total)],
        customer: OrderCustomer(name: name, phone: '+234 803 000 0000', address: '1 Test Street, Lagos', landmark: 'Gate', riderNote: 'Call first', payment: 'Card', giftWrap: 'adire', giftNote: 'Enjoy'),
      )
    ));
  }

  @override
  Future<String> place(OrderDraft d) async {
    await _go();
    if (refuseOrder case final p?) throw AraFailure(p);
    if (refs.add(d.clientRef)) add(signedIn!.id, signedIn!.name, total: d.expectedTotal);
    if (loseAnswer) {
      loseAnswer = false;
      throw const AraFailure(AraProblem.offline);
    }
    return table.last.$2.rowId!;
  }

  @override
  Future<void> requestReturn(String rowId, String reason) => _go();

  @override
  Stream<void> changes() => _changed.stream;

  @override
  Future<List<Order>> all() async {
    await _go();
    return [for (final (_, o) in table.reversed) o];
  }

  @override
  Future<void> moveTo(String rowId, OrderStage stage) async {
    await _go();
    final i = table.indexWhere((r) => r.$2.rowId == rowId);
    table[i] = (table[i].$1, table[i].$2.withStage(stage));
    _changed.add(null);
  }
}

/// The catalogue half of [FakeBackend], apart because both halves have a `load`.
class FakeCatalogue implements CatalogueService {
  FakeCatalogue(this.back);
  final FakeBackend back;

  @override
  Future<List<StockItem>> load() async {
    await back._go();
    return [StockItem(id: 'eko-50', prices: back.eko50, available: !back.soldOut.contains('eko-50'))];
  }
}

class MemoryStore implements LocalStore {
  Map<String, dynamic>? data;

  @override
  Map<String, dynamic>? read() => data;

  @override
  Future<void> write(Map<String, dynamic> d) async => data = d;
}
