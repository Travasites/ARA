import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../data/catalog.dart';
import '../data/city.dart';

// ─────────────────────────────── Models ───────────────────────────────

enum LineKind { bottle, discoverySet }

@immutable
class BagLine {
  const BagLine.bottle(this.scentId, this.volume, {this.qty = 1})
      : kind = LineKind.bottle,
        picks = const [];
  const BagLine.discoverySet(this.picks, {this.qty = 1})
      : kind = LineKind.discoverySet,
        scentId = null,
        volume = null;

  final LineKind kind;
  final String? scentId;
  final Volume? volume;
  final List<String> picks;
  final int qty;

  Scent? get scent => scentId == null ? null : scentById(scentId!);

  int unitPrice(City city) =>
      kind == LineKind.bottle ? bottlePrice(city, volume!) : discoverySetPrice(city);

  String get title => kind == LineKind.bottle ? scent!.name : 'Discovery set';
  String get subtitle => kind == LineKind.bottle
      ? '${scent!.concentration.split(' ').first} · ${volume!.label} · sealed'
      : '${picks.length} × 2 ml · credited to a bottle';

  BagLine withQty(int q) => kind == LineKind.bottle
      ? BagLine.bottle(scentId!, volume!, qty: q)
      : BagLine.discoverySet(picks, qty: q);

  bool sameItem(BagLine o) =>
      kind == o.kind && scentId == o.scentId && volume == o.volume && _sameList(picks, o.picks);
}

bool _sameList(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Credit from an earlier 2 ml sample or discovery set, usable on a full bottle.
@immutable
class SampleCredit {
  const SampleCredit({required this.label, required this.scentId, required this.expires, required this.from});
  final String label;

  /// null = any full bottle (discovery set credit); otherwise only that scent.
  final String? scentId;
  final DateTime expires;
  final String from;
}

enum GiftWrap {
  adire('Adire indigo', 0xFF141B30, free: true),
  laterite('Laterite', 0xFFA4482B),
  ivory('Ivory & brass', 0xFFF4EEE4);

  const GiftWrap(this.label, this.argb, {this.free = false});
  final String label;
  final int argb;
  final bool free;
}

@immutable
class GiftOptions {
  const GiftOptions({
    this.enabled = false,
    this.wrap = GiftWrap.adire,
    this.note = '',
    this.hidePrices = true,
    this.sendToSomeoneElse = false,
    this.deliverOnDate = false,
  });
  final bool enabled;
  final GiftWrap wrap;
  final String note;
  final bool hidePrices;
  final bool sendToSomeoneElse;
  final bool deliverOnDate;

  GiftOptions copyWith({bool? enabled, GiftWrap? wrap, String? note, bool? hidePrices, bool? sendToSomeoneElse, bool? deliverOnDate}) =>
      GiftOptions(
        enabled: enabled ?? this.enabled,
        wrap: wrap ?? this.wrap,
        note: note ?? this.note,
        hidePrices: hidePrices ?? this.hidePrices,
        sendToSomeoneElse: sendToSomeoneElse ?? this.sendToSomeoneElse,
        deliverOnDate: deliverOnDate ?? this.deliverOnDate,
      );
}

enum DeliverySlot {
  fastest('Fastest', ''),
  morning('Tomorrow, 10 am – 2 pm', 'Morning window'),
  afternoon('Tomorrow, 2–6 pm', 'Afternoon window'),
  collect('Collect from the maison', 'Ikoyi studio, from tomorrow 11 am');

  const DeliverySlot(this.title, this.detail);
  final String title;
  final String detail;

  String titleFor(City c) => this == DeliverySlot.fastest ? c.fastestSlot : title;
  String detailFor(City c) => this == DeliverySlot.fastest
      ? (c == City.lagos ? 'Order in the next 2 h 15 min' : 'Next-day delivery')
      : (this == DeliverySlot.collect && c != City.lagos ? 'Partner boutique, from tomorrow 11 am' : detail);
}

enum PayKind { transfer, phone, card, ussd }

@immutable
class PayMethod {
  const PayMethod(this.kind, this.title, this.detail, {this.popular = false});
  final PayKind kind;
  final String title;
  final String detail;
  final bool popular;

  /// Shown in the order most people in each city choose.
  static List<PayMethod> forCity(City city) => switch (city) {
        City.lagos => const [
            PayMethod(PayKind.transfer, 'Bank transfer', 'Pay to a one-time account. Confirms in about a minute.', popular: true),
            PayMethod(PayKind.card, 'Card', 'Verve, Mastercard or Visa'),
            PayMethod(PayKind.ussd, 'USSD', 'Dial a code from any phone'),
          ],
        City.accra => const [
            PayMethod(PayKind.phone, 'MTN MoMo', 'Approve on your phone with your PIN', popular: true),
            PayMethod(PayKind.phone, 'Other mobile money', 'Approve on your phone'),
            PayMethod(PayKind.card, 'Card', 'Mastercard or Visa'),
          ],
        City.nairobi => const [
            PayMethod(PayKind.phone, 'M-Pesa', 'A prompt appears on your phone. Enter your PIN.', popular: true),
            PayMethod(PayKind.card, 'Card', 'Mastercard or Visa'),
          ],
      };
}

enum OrderStage { confirmed, packed, withRider, delivered }

@immutable
class Order {
  const Order({
    required this.id,
    required this.placedLabel,
    required this.summary,
    required this.total,
    required this.city,
    required this.slotLabel,
    required this.stage,
    required this.handOverCode,
    this.returnable = false,
    this.returnWindowClosed = false,
  });
  final String id;
  final String placedLabel;
  final String summary;
  final int total;
  final City city;
  final String slotLabel;
  final OrderStage stage;
  final String handOverCode;
  final bool returnable;
  final bool returnWindowClosed;
}

@immutable
class Certificate {
  const Certificate({
    required this.serial,
    required this.scentId,
    required this.volume,
    required this.batch,
    required this.filled,
    required this.firstVerified,
  });
  final String serial;
  final String scentId;
  final Volume volume;
  final String batch;
  final String filled;
  final String firstVerified;
}

enum VerifyOutcome { genuineFirst, genuineAgain, seenElsewhere, notRecognised }

@immutable
class VerifyResult {
  const VerifyResult(this.outcome, [this.certificate]);
  final VerifyOutcome outcome;
  final Certificate? certificate;
}

class FinderQuestion {
  const FinderQuestion(this.title, this.hint, this.options, {this.max = 1});
  final String title;
  final String hint;

  /// key → (label, detail)
  final List<(String, String, String)> options;
  final int max;
}

const finderQuestions = [
  FinderQuestion('Which families draw you in?', 'Pick up to two.', [
    ('fresh', 'Fresh', 'Citrus, sea air, clean'),
    ('floral', 'Floral', 'Petals, soft and bright'),
    ('woody', 'Woody & spicy', 'Pepper, incense, woods'),
    ('amber', 'Amber & sweet', 'Cocoa, vanilla, resins'),
    ('green', 'Green', 'Tea, leaves, first rain'),
  ], max: 2),
  FinderQuestion('How sweet do you like it?', 'Pick one.', [
    ('not', 'Not sweet', 'Dry and crisp'),
    ('little', 'A little', 'Soft fruit or flowers'),
    ('sweet', 'Rich and sweet', 'Warm, gourmand'),
  ]),
  FinderQuestion('When will you wear it most?', 'Pick up to two.', [
    ('day', 'In the day heat', 'Outdoors, 28°C and up'),
    ('office', 'In air-con', 'Office, car, malls'),
    ('night', 'Evenings out', 'Dinners, parties, dates'),
    ('rain', 'Rainy season', 'Cooler, humid days'),
  ], max: 2),
  FinderQuestion('How noticeable should it be?', 'Pick one.', [
    ('soft', 'Close to the skin', 'Only people near you notice'),
    ('moderate', 'Noticeable', 'A soft trail'),
    ('strong', 'Room-filling', 'It arrives before you'),
  ]),
  FinderQuestion('Any notes to avoid?', 'Pick any, or none.', [
    ('no-oud', 'Oud and smoke', ''),
    ('no-floral', 'Strong florals', ''),
    ('no-sweet', 'Sweet notes', ''),
    ('none', 'Nothing to avoid', ''),
  ], max: 4),
];

@immutable
class FinderMatch {
  const FinderMatch(this.scent, this.percent, this.reason);
  final Scent scent;
  final int percent;
  final String reason;
}

// ─────────────────────────────── State ───────────────────────────────

/// Front-end app state with mock data. Replace the seeded values with real
/// services when the back end is connected.
class AppState extends ChangeNotifier {
  AppState({bool seed = true}) {
    if (seed) _seed();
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
  String get displayName => _signedIn ? 'Tolu A.' : 'Guest';
  String get initials => _signedIn ? 'TA' : 'G';
  void signIn() {
    _signedIn = true;
    notifyListeners();
  }

  void continueAsGuest() {
    _signedIn = false;
    notifyListeners();
  }

  void signOut() {
    _signedIn = false;
    notifyListeners();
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
      c.scentId == null ? discoverySetPrice(_city) : bottlePrice(_city, Volume.ml2);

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
  final String addressTitle = 'Home';
  String get addressLines => switch (_city) {
        City.lagos => 'Flat 4B, 12 Palm Grove Close\nLekki Phase 1, Lagos',
        City.accra => 'House 7, Orchid Lane\nEast Legon, Accra',
        City.nairobi => 'Apartment 12, Jacaranda Court\nWestlands, Nairobi',
      };
  String get landmark => 'Blue gate after the pharmacy';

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
  Order? get activeOrder => _active;
  final List<Order> _past = [];
  List<Order> get pastOrders => List.unmodifiable(_past);
  int _orderSeq = 10482;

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
    _active = Order(
      id: o.id,
      placedLabel: o.placedLabel,
      summary: o.summary,
      total: o.total,
      city: o.city,
      slotLabel: o.slotLabel,
      stage: OrderStage.values[o.stage.index + 1],
      handOverCode: o.handOverCode,
    );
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
  bool get offline => flag('qa.offline');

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
