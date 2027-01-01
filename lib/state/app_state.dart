import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../data/catalog.dart';
import '../data/city.dart';
import '../services/local_store.dart';
import '../services/services.dart';
import 'models.dart';

export 'models.dart';

// ─────────────────────────────── State ───────────────────────────────

enum LoadStatus { loading, ready, error }

/// What the customer's screens show and do. With [services] it runs on the real
/// back end; without them (tests and the design gallery) it uses sample data.
class AppState extends ChangeNotifier {
  AppState({bool seed = true, this.services, this.store}) {
    Stock.clear();
    if (live) {
      _restore();
    } else if (seed) {
      _seed();
    }
  }

  final AraServices? services;
  final LocalStore? store;
  bool get live => services != null;

  bool _disposed = false;
  Timer? _saveTimer;

  @override
  void notifyListeners() {
    if (_disposed) return;
    super.notifyListeners();
    if (store != null) {
      _saveTimer?.cancel();
      _saveTimer = Timer(const Duration(milliseconds: 250), saveNow);
    }
  }

  // ── Kept on this device ──

  Future<void> saveNow() async {
    _saveTimer?.cancel();
    await store?.write({
      'city': _city.name,
      'welcomed': _welcomed,
      'bag': [for (final l in _bag) l.toJson()],
      'saved': _saved.toList(),
      'picks': _picks,
      'certificates': [for (final c in _certificates) c.toJson()],
      'flags': {for (final e in _flags.entries) if (!e.key.startsWith('qa.')) e.key: e.value},
    });
  }

  void _restore() {
    final j = store?.read();
    if (j == null) return;
    try {
      _city = City.values.byName(j['city'] as String);
      _welcomed = j['welcomed'] as bool;
      _bag.addAll((j['bag'] as List).cast<Map<String, dynamic>>().map(BagLine.fromJson).nonNulls);
      _saved.addAll((j['saved'] as List).cast<String>());
      _picks.addAll((j['picks'] as List).cast<String>());
      _certificates.addAll((j['certificates'] as List).cast<Map<String, dynamic>>().map(Certificate.fromJson));
      _flags.addAll((j['flags'] as Map).cast<String, bool>());
    } on Object {
      // Saved by an older version: keep whatever was read.
    }
  }

  bool _welcomed = false;

  /// True once someone has been past the sign-in screen on this device.
  bool get welcomed => _welcomed || _signedIn;

  // ── Loading from the back end ──

  LoadStatus _catalogue = LoadStatus.loading;
  LoadStatus get catalogueStatus => live ? _catalogue : LoadStatus.ready;
  LoadStatus _ordersStatus = LoadStatus.loading;
  LoadStatus get ordersStatus => live ? _ordersStatus : LoadStatus.ready;
  bool _netDown = false;
  StreamSubscription<bool>? _authSub;
  StreamSubscription<void>? _orderSub;
  Account? _account;
  Account? get account => _account;
  bool get isOwner => _account?.isOwner ?? false;
  bool get isSharedDemo => _account?.isDemo ?? false;

  /// Loads everything. Called once when the app opens.
  Future<void> start() async {
    final s = services;
    if (s == null) return;
    _authSub = s.auth.signedInChanges.listen((signedIn) {
      if (!signedIn && _signedIn) _forgetAccount();
    });
    await Future.wait([loadCatalogue(), loadAccount()]);
  }

  /// Tries again after a lost connection or an error.
  Future<void> retry() async {
    setFlag('qa.offline', false);
    if (live) await Future.wait([loadCatalogue(), loadAccount()]);
  }

  void _note(AraFailure f) => _netDown = f.problem == AraProblem.offline;

  Future<void> loadCatalogue() async {
    if (_catalogue == LoadStatus.error) {
      _catalogue = LoadStatus.loading;
      notifyListeners();
    }
    try {
      final items = await services!.catalogue.load();
      if (_disposed) return;
      Stock.set(prices: {for (final i in items) i.id: i.prices}, soldOut: {for (final i in items) if (!i.available) i.id});
      _catalogue = LoadStatus.ready;
      _netDown = false;
    } on AraFailure catch (f) {
      _note(f);
      // Keep showing the prices already loaded; the server checks them again at checkout.
      if (_catalogue != LoadStatus.ready) _catalogue = LoadStatus.error;
    }
    notifyListeners();
  }

  Future<void> loadAccount() async {
    try {
      final a = await services!.auth.load();
      if (_disposed) return;
      _account = a;
      _signedIn = a != null;
      if (a == null) {
        _ordersStatus = LoadStatus.ready;
      } else {
        _welcomed = true;
        _orderSub ??= services!.orders.changes().listen((_) => loadOrders());
        await loadOrders();
      }
    } on AraFailure catch (f) {
      _note(f);
      _ordersStatus = LoadStatus.error;
    }
    notifyListeners();
  }

  Future<void> loadOrders() async {
    if (!live || !_signedIn) return;
    if (_ordersStatus == LoadStatus.error) {
      _ordersStatus = LoadStatus.loading;
      notifyListeners();
    }
    final who = _account?.id;
    try {
      final (orders, credits) = await (services!.orders.mine(), services!.orders.credits()).wait;
      // Someone signed out or switched account while this was loading.
      if (_disposed || _account?.id != who) return;
      _liveOrders = orders;
      _credits
        ..clear()
        ..addAll(credits);
      _ordersStatus = LoadStatus.ready;
      _netDown = false;
    } on ParallelWaitError<Object?, (AsyncError?, AsyncError?)> catch (e) {
      final cause = (e.errors.$1 ?? e.errors.$2)?.error;
      _note(cause is AraFailure ? cause : const AraFailure(AraProblem.other));
      if (_liveOrders.isEmpty) _ordersStatus = LoadStatus.error;
    }
    notifyListeners();
  }

  void _forgetAccount() {
    _orderSub?.cancel();
    _orderSub = null;
    _account = null;
    _signedIn = false;
    _liveOrders = [];
    _credits.clear();
    // The next person on this device must not see these.
    _bag.clear();
    _saved.clear();
    _certificates.clear();
    _gift = const GiftOptions();
    riderNote = '';
    notifyListeners();
  }

  // Region
  City _city = City.lagos;
  City get city => _city;
  void setCity(City c) {
    if (c == _city) return;
    _city = c;
    _paymentIndex = 0;
    notifyListeners();
  }

  // Account
  bool _signedIn = false;
  bool get signedIn => _signedIn;
  String get displayName => !_signedIn ? 'Guest' : (_account == null ? 'Tolu A.' : (_account!.name.isEmpty ? 'My account' : _account!.name));
  String get initials {
    final words = displayName.split(' ').where((w) => w.isNotEmpty);
    return !_signedIn ? 'G' : words.take(2).map((w) => w.characters.first.toUpperCase()).join();
  }

  /// Signs in. Throws an [AraFailure] with a message to show if it doesn't work.
  Future<void> signIn([String email = '', String password = '']) async {
    if (!live) {
      _signedIn = true;
      notifyListeners();
      return;
    }
    await services!.auth.signIn(email, password);
    await loadAccount();
    if (!_signedIn) throw const AraFailure(AraProblem.offline);
  }

  /// Returns false if the person has to confirm their email before signing in.
  Future<bool> signUp({required String name, required String email, required String password}) async {
    if (!live) {
      await signIn();
      return true;
    }
    if (!await services!.auth.signUp(name: name, email: email, password: password)) return false;
    await loadAccount();
    return true;
  }

  void continueAsGuest() {
    _welcomed = true;
    notifyListeners();
  }

  Future<void> signOut() async {
    try {
      await services?.auth.signOut();
    } on AraFailure {
      // Offline: still sign out on this device.
    }
    _forgetOrReset();
  }

  void _forgetOrReset() {
    if (live) {
      _forgetAccount();
    } else {
      _signedIn = false;
      notifyListeners();
    }
  }

  Future<void> deleteAccount() async {
    await services?.auth.deleteAccount();
    _forgetOrReset();
  }

  // Tabs: 0 Maison, 1 Shop, 2 Bag, 3 Me (Verify is the centre button).
  final ValueNotifier<int> tab = ValueNotifier<int>(0);

  // Bag
  final List<BagLine> _bag = [];
  List<BagLine> get bag => List.unmodifiable(_bag);
  int get bagCount => _bag.fold(0, (n, l) => n + l.qty);
  bool get bagEmpty => _bag.isEmpty;

  void addBottle(String scentId, Volume volume) => _add(BagLine.bottle(scentId, volume));
  void addDiscoverySet(List<String> picks) => _add(BagLine.discoverySet(List.of(picks)));
  void addSamples(Iterable<String> scentIds) {
    for (final id in scentIds) {
      _merge(BagLine.bottle(id, Volume.ml2));
    }
    notifyListeners();
  }

  void _add(BagLine line) {
    _merge(line);
    notifyListeners();
  }

  void _merge(BagLine line) {
    final i = _bag.indexWhere(line.sameItem);
    if (i >= 0) {
      _bag[i] = _bag[i].withQty(_bag[i].qty + line.qty);
    } else {
      _bag.add(line);
    }
  }

  void changeQty(int index, int delta) {
    if (index < 0 || index >= _bag.length) return;
    final q = _bag[index].qty + delta;
    if (q <= 0) {
      _bag.removeAt(index);
    } else {
      _bag[index] = _bag[index].withQty(math.min(q, 9));
    }
    notifyListeners();
  }

  // Credits
  final List<SampleCredit> _credits = [];
  List<SampleCredit> get credits => List.unmodifiable(_credits);
  int creditValue(SampleCredit c) =>
      c.scentId == null ? discoverySetPrice(_city) : bottlePrice(_city, Volume.ml2, c.scentId!);

  /// Credits that apply to the current bag: each needs a full bottle it can sit on.
  List<SampleCredit> get appliedCredits {
    final fullBottles = _bag.where((l) => l.kind == LineKind.bottle && l.volume!.isFullBottle).toList();
    if (fullBottles.isEmpty) return const [];
    return _credits.where((c) => c.scentId == null || fullBottles.any((l) => l.scentId == c.scentId)).toList();
  }

  int get subtotal => _bag.fold(0, (n, l) => n + l.unitPrice(_city) * l.qty);
  int get creditApplied => math.min(subtotal, appliedCredits.fold(0, (n, c) => n + creditValue(c)));
  int get afterCredit => subtotal - creditApplied;
  bool get freeDelivery => afterCredit >= _city.freeDeliveryOver || _slot == DeliverySlot.collect;
  int get deliveryFee => _bag.isEmpty || freeDelivery ? 0 : _city.deliveryFee;
  int get wrapFee => _gift.enabled && !_gift.wrap.free ? _city.paidWrap : 0;
  int get total => afterCredit + deliveryFee + wrapFee;

  // Gift, delivery, payment
  GiftOptions _gift = const GiftOptions();
  GiftOptions get gift => _gift;
  void updateGift(GiftOptions g) {
    _gift = g;
    notifyListeners();
  }

  DeliverySlot _slot = DeliverySlot.fastest;
  DeliverySlot get slot => _slot;
  void setSlot(DeliverySlot s) {
    _slot = s;
    notifyListeners();
  }

  String riderNote = '';
  String get addressTitle => 'Home';
  String get addressLines => live ? (_account?.address ?? '') : _sampleAddress;
  bool get needsAddress => live && addressLines.trim().isEmpty && _slot != DeliverySlot.collect;
  String get phone => _account?.phone ?? '';

  Future<void> saveDetails({required String phone, required String address, required String landmark}) async {
    await services?.auth.saveDetails(phone: phone, address: address, landmark: landmark);
    _account = _account?.withDetails(phone: phone, address: address, landmark: landmark);
    notifyListeners();
  }

  String get _sampleAddress => switch (_city) {
        City.lagos => 'Flat 4B, 12 Palm Grove Close\nLekki Phase 1, Lagos',
        City.accra => 'House 7, Orchid Lane\nEast Legon, Accra',
        City.nairobi => 'Apartment 12, Jacaranda Court\nWestlands, Nairobi',
      };
  String get landmark => live ? (_account?.landmark ?? '') : 'Blue gate after the pharmacy';

  /// The part of town in [addressLines], short enough for a certificate.
  String get area => switch (_city) {
        City.lagos => 'Lekki',
        City.accra => 'East Legon',
        City.nairobi => 'Westlands',
      };

  int _paymentIndex = 0;
  int get paymentIndex => _paymentIndex;
  List<PayMethod> get payMethods => PayMethod.forCity(_city);
  PayMethod get payMethod => payMethods[_paymentIndex.clamp(0, payMethods.length - 1)];
  void setPayment(int i) {
    _paymentIndex = i;
    notifyListeners();
  }

  /// When the one-time transfer account stops accepting money.
  DateTime? transferDeadline;

  /// 30 minutes in the app; the design QA gallery can shorten it to test expiry.
  Duration transferWindow = const Duration(minutes: 30);
  void setTransferWindow(Duration d) {
    transferWindow = d;
    notifyListeners();
  }

  void openTransferWindow() {
    transferDeadline = DateTime.now().add(transferWindow);
  }

  // Orders
  Order? _active;
  List<Order> _liveOrders = [];

  /// Orders still on their way, newest first.
  List<Order> get activeOrders => live ? _liveOrders.where((o) => o.stage != OrderStage.delivered).toList() : [?_active];
  Order? get activeOrder => activeOrders.firstOrNull;
  final List<Order> _past = [];
  List<Order> get pastOrders => live ? _liveOrders.where((o) => o.stage == OrderStage.delivered).toList() : List.unmodifiable(_past);
  int _orderSeq = 10482;

  bool _placing = false;
  bool get placing => _placing;
  String? _draftKey;
  String _clientRef = '';

  /// Sends the bag as an order and returns it. Throws an [AraFailure] if it
  /// doesn't go through; the bag is kept, and trying again can't order twice.
  Future<Order> submitOrder() async {
    if (!live) return placeOrder();
    if (!_signedIn) throw const AraFailure(AraProblem.signedOut);
    if (needsAddress) throw const AraFailure(AraProblem.addressNeeded);
    if (_placing) throw const AraFailure(AraProblem.other);
    final key = jsonEncode([_city.name, _slot.name, total, for (final l in _bag) l.toJson()]);
    if (key != _draftKey) {
      _draftKey = key;
      _clientRef = _newUuid();
    }
    final sent = total;
    final lines = [for (final l in _bag) OrderLine(itemId: l.itemId, name: l.kind == LineKind.bottle ? '${l.title} ${l.volume!.label}' : l.title, qty: l.qty, unitPrice: l.unitPrice(_city))];
    _placing = true;
    notifyListeners();
    try {
      final rowId = await services!.orders.place(OrderDraft(
        clientRef: _clientRef,
        city: _city,
        lines: List.of(_bag),
        slot: _slot,
        address: _slot == DeliverySlot.collect && addressLines.isEmpty ? 'Collect from the maison' : addressLines,
        landmark: landmark,
        riderNote: riderNote,
        gift: _gift.enabled ? _gift : null,
        payment: payMethod.title,
        expectedTotal: sent,
      ));
      _draftKey = null;
      final city = _city, slot = _slot;
      await loadOrders();
      _bag.clear();
      _gift = const GiftOptions();
      riderNote = '';
      transferDeadline = null;
      return _liveOrders.where((o) => o.rowId == rowId).firstOrNull ??
          // Placed, but the list couldn't load just now.
          Order(
            id: 'received',
            rowId: rowId,
            placedLabel: 'Today',
            summary: lines.map((l) => l.name).join(' + '),
            total: sent,
            city: city,
            slotLabel: slot.titleFor(city),
            stage: OrderStage.confirmed,
            handOverCode: '',
            lines: lines,
          );
    } on AraFailure catch (f) {
      _note(f);
      if (f.problem == AraProblem.priceChanged || f.problem == AraProblem.soldOut) {
        await Future.wait([loadCatalogue(), loadOrders()]);
      }
      rethrow;
    } finally {
      _placing = false;
      notifyListeners();
    }
  }

  static String _newUuid() {
    final r = math.Random.secure();
    final b = List.generate(16, (_) => r.nextInt(256));
    b[6] = (b[6] & 0x0f) | 0x40;
    b[8] = (b[8] & 0x3f) | 0x80;
    final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
    return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
  }

  Future<void> requestReturn(Order o, String reason) async {
    if (!live) return;
    await services!.orders.requestReturn(o.rowId!, reason);
    await loadOrders();
  }

  /// Places a sample order, for the design demo and tests.
  Order placeOrder() {
    final summary = _bag.map((l) => l.kind == LineKind.bottle ? '${l.title} ${l.volume!.label}' : 'Discovery set').join(' + ');
    final order = Order(
      id: 'ÀRÀ-${_orderSeq++}',
      placedLabel: 'Today',
      summary: summary.isEmpty ? 'Your order' : summary,
      total: total,
      city: _city,
      slotLabel: _slot.titleFor(_city),
      stage: OrderStage.confirmed,
      handOverCode: '4827',
    );
    final used = appliedCredits.toSet();
    _credits.removeWhere(used.contains);
    for (final l in _bag) {
      if (l.kind == LineKind.discoverySet) {
        _credits.add(SampleCredit(label: 'Discovery set credit', scentId: null, expires: DateTime.now().add(const Duration(days: 30)), from: order.id));
      } else if (l.volume == Volume.ml2) {
        _credits.add(SampleCredit(label: '${l.title} 2 ml credit', scentId: l.scentId, expires: DateTime.now().add(const Duration(days: 30)), from: order.id));
      }
    }
    _active = order;
    _bag.clear();
    _gift = const GiftOptions();
    transferDeadline = null;
    notifyListeners();
    return order;
  }

  /// Moves the active order one stage on (used by the tracking demo).
  void advanceActiveOrder() {
    final o = _active;
    if (o == null || o.stage == OrderStage.delivered) return;
    _active = o.withStage(OrderStage.values[o.stage.index + 1]);
    notifyListeners();
  }

  // Wishlist & alerts
  final Set<String> _saved = {};
  bool isSaved(String id) => _saved.contains(id);
  List<Scent> get savedScents => catalog.where((s) => _saved.contains(s.id)).toList();
  void toggleSaved(String id) {
    if (!_saved.remove(id)) _saved.add(id);
    notifyListeners();
  }

  final Map<String, bool> _flags = {
    'alert.restock': true,
    'alert.new': true,
    'alert.price': false,
    'alert.events': false,
    'notify.orders': true,
    'notify.restock': true,
    'notify.offers': false,
    'app.dataSaver': true,
    'app.reduceMotion': false,
    'app.faceId': true,
    'qa.offline': false,
  };
  bool flag(String key) => _flags[key] ?? false;
  void setFlag(String key, bool value) {
    _flags[key] = value;
    notifyListeners();
  }

  bool get reduceMotion => flag('app.reduceMotion');
  bool get offline => flag('qa.offline') || _netDown;

  // Certificates & verification
  final List<Certificate> _certificates = [];
  List<Certificate> get certificates => List.unmodifiable(_certificates);

  static String normaliseSerial(String raw) =>
      raw.toUpperCase().replaceAll('À', 'A').replaceAll(RegExp(r'[^A-Z0-9]'), '');

  /// Demo verification. Real checks run against the maison's serial registry.
  VerifyResult verifySerial(String raw) {
    final s = normaliseSerial(raw);
    if (s.length != 8) return const VerifyResult(VerifyOutcome.notRecognised);
    final known = _certificates.where((c) => normaliseSerial(c.serial) == s);
    if (known.isNotEmpty) return VerifyResult(VerifyOutcome.genuineAgain, known.first);
    if (s == 'AR7KQ2M9') {
      return VerifyResult(
        VerifyOutcome.genuineFirst,
        Certificate(serial: 'ÀR7K-Q2M9', scentId: 'eko', volume: Volume.ml50, batch: 'EKD-26-11', filled: 'November 2026, Lagos', firstVerified: 'Today, 6:42 pm · $area'),
      );
    }
    if (s == 'AR3PX8L1') {
      return const VerifyResult(
        VerifyOutcome.seenElsewhere,
        Certificate(serial: 'ÀR3P-X8L1', scentId: 'zobo', volume: Volume.ml50, batch: 'ZBS-26-09', filled: 'September 2026, Lagos', firstVerified: '14 Oct, 2:10 pm · Ikeja'),
      );
    }
    return const VerifyResult(VerifyOutcome.notRecognised);
  }

  void saveCertificate(Certificate c) {
    if (_certificates.any((x) => x.serial == c.serial)) return;
    _certificates.add(c);
    notifyListeners();
  }

  // Discovery set builder
  final List<String> _picks = [];
  List<String> get discoveryPicks => List.unmodifiable(_picks);
  void togglePick(String id) {
    if (_picks.contains(id)) {
      _picks.remove(id);
    } else if (_picks.length < 6) {
      _picks.add(id);
    }
    notifyListeners();
  }

  void fillPicks() {
    for (final s in catalog) {
      if (_picks.length >= 6) break;
      if (!_picks.contains(s.id)) _picks.add(s.id);
    }
    notifyListeners();
  }

  // Scent Finder
  final List<Set<String>> _answers = List.generate(finderQuestions.length, (_) => <String>{});
  Set<String> answers(int q) => Set.unmodifiable(_answers[q]);
  void toggleAnswer(int q, String key) {
    final a = _answers[q];
    final max = finderQuestions[q].max;
    if (a.contains(key)) {
      a.remove(key);
    } else if (max == 1) {
      a
        ..clear()
        ..add(key);
    } else {
      if (key == 'none') a.clear();
      a.remove('none');
      if (a.length >= max) a.remove(a.first);
      a.add(key);
    }
    notifyListeners();
  }

  void resetFinder() {
    for (final a in _answers) {
      a.clear();
    }
    notifyListeners();
  }

  List<String> get finderChips {
    final labels = <String>[];
    for (var q = 0; q < finderQuestions.length - 1; q++) {
      for (final o in finderQuestions[q].options) {
        if (_answers[q].contains(o.$1)) labels.add(o.$2);
      }
    }
    return labels.take(4).toList();
  }

  /// Simple trait scoring for the front end. Swap for the real recommender later.
  List<FinderMatch> finderMatches() {
    final picked = <String>{for (final a in _answers.take(4)) ...a};
    final avoid = _answers.last;
    final scored = <(Scent, double)>[];
    for (final s in catalog) {
      var score = 0.0;
      for (final t in picked) {
        if (s.traits.contains(t)) score += 1;
      }
      if (avoid.contains('no-oud') && s.id == 'eko') score -= 2;
      if (avoid.contains('no-floral') && s.traits.contains('floral')) score -= 2;
      if (avoid.contains('no-sweet') && s.traits.contains('sweet')) score -= 2;
      scored.add((s, score));
    }
    scored.sort((a, b) => b.$2.compareTo(a.$2));
    final best = math.max(1.0, scored.first.$2);
    return [
      for (final (s, score) in scored.take(3))
        FinderMatch(s, (68 + 26 * (score.clamp(0, best) / best)).round(), _reason(s, picked)),
    ];
  }

  String _reason(Scent s, Set<String> picked) {
    final hits = <String>[
      for (final q in finderQuestions.take(4))
        for (final o in q.options)
          if (picked.contains(o.$1) && s.traits.contains(o.$1)) o.$2.toLowerCase(),
    ];
    if (hits.isEmpty) return '${s.family}: ${s.tagline}';
    return 'You chose ${hits.take(3).join(', ')}. ${s.tagline}';
  }

  // Seed data for the demo
  void _seed() {
    _saved.addAll(['shea', 'rain']);
    _credits.add(SampleCredit(label: 'Èkó Dusk 2 ml credit', scentId: 'eko', expires: DateTime(2026, 12, 18), from: '18 Nov'));
    _bag
      ..add(const BagLine.bottle('eko', Volume.ml50))
      ..add(const BagLine.discoverySet(['eko', 'zobo', 'harbour', 'rain', 'kola', 'shea']));
    _picks.addAll(['eko', 'zobo', 'harbour', 'kola']);
    _answers[0].add('fresh');
    _answers[1].add('not');
    _answers[2].add('day');
    _answers[3].add('moderate');
    _certificates.addAll(const [
      Certificate(serial: 'ÀR2H-T6W4', scentId: 'harbour', volume: Volume.ml100, batch: 'HBS-26-10', filled: 'October 2026, Lagos', firstVerified: '3 Dec, 11:05 am · Lekki'),
      Certificate(serial: 'ÀR9Z-B1C7', scentId: 'zobo', volume: Volume.ml50, batch: 'ZBS-26-08', filled: 'August 2026, Lagos', firstVerified: '3 Oct, 7:40 pm · Ikoyi'),
    ]);
    _past.addAll(const [
      Order(id: 'ÀRÀ-10377', placedLabel: '2 Dec', summary: 'Harbour Salt 100 ml', total: 220000, city: City.lagos, slotLabel: '', stage: OrderStage.delivered, handOverCode: '', returnable: true),
      Order(id: 'ÀRÀ-10291', placedLabel: '18 Nov', summary: 'Èkó Dusk 2 ml sample', total: 9500, city: City.lagos, slotLabel: '', stage: OrderStage.delivered, handOverCode: ''),
      Order(id: 'ÀRÀ-10110', placedLabel: '2 Oct', summary: 'Zobo Silk 50 ml, gift', total: 145000, city: City.lagos, slotLabel: '', stage: OrderStage.delivered, handOverCode: '', returnWindowClosed: true),
    ]);
  }

  @override
  void dispose() {
    _disposed = true;
    _saveTimer?.cancel();
    _authSub?.cancel();
    _orderSub?.cancel();
    tab.dispose();
    super.dispose();
  }
}

/// Makes [AppState] available to the widget tree.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  /// Subscribes the caller to changes.
  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Reads without subscribing (for callbacks).
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;

  static AppState? maybeRead(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()?.notifier;
}
