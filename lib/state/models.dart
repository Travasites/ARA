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

  /// This size or set in the shop's item list.
  String get itemId => kind == LineKind.bottle ? '$scentId-${volume!.ml}' : discoverySetId;

  Map<String, dynamic> toJson() => {'scent': scentId, 'ml': volume?.ml, 'picks': picks, 'qty': qty};

  /// Null if the saved line no longer matches anything in the shop.
  static BagLine? fromJson(Map<String, dynamic> j) {
    final qty = (j['qty'] as int).clamp(1, 9);
    if (j['scent'] == null) return BagLine.discoverySet([...(j['picks'] as List).cast<String>()], qty: qty);
    final scent = catalog.where((s) => s.id == j['scent']).firstOrNull;
    final volume = Volume.values.where((v) => v.ml == j['ml']).firstOrNull;
    return scent == null || volume == null ? null : BagLine.bottle(scent.id, volume, qty: qty);
  }

  Scent? get scent => scentId == null ? null : scentById(scentId!);

  int unitPrice(City city) =>
      kind == LineKind.bottle ? bottlePrice(city, volume!, scentId!) : discoverySetPrice(city);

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
      ? (c == City.lagos && City.sameDayOpen() ? 'Order before 2 pm' : 'Next-day delivery')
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
class OrderLine {
  const OrderLine({required this.itemId, required this.name, required this.qty, required this.unitPrice});
  final String itemId;
  final String name;
  final int qty;
  final int unitPrice;

  bool get isFullBottle => itemId.endsWith('-50') || itemId.endsWith('-100');
}

/// Who an order is for, as the owner needs it.
@immutable
class OrderCustomer {
  const OrderCustomer({required this.name, required this.phone, required this.address, required this.landmark, required this.riderNote, required this.payment, this.giftWrap, this.giftNote = ''});
  final String name;
  final String phone;
  final String address;
  final String landmark;
  final String riderNote;
  final String payment;
  final String? giftWrap;
  final String giftNote;
}

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// 'Today', or a date such as '2 Dec'.
String dayLabel(DateTime d) {
  final now = DateTime.now();
  return d.year == now.year && d.month == now.month && d.day == now.day ? 'Today' : '${d.day} ${_months[d.month - 1]}';
}

/// '6:42 pm'.
String timeLabel(DateTime d) => '${(d.hour + 11) % 12 + 1}:${d.minute.toString().padLeft(2, '0')} ${d.hour < 12 ? 'am' : 'pm'}';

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
    this.returnBooked = false,
    this.rowId,
    this.placedAt,
    this.lines = const [],
    this.credit = 0,
    this.deliveryFee = 0,
    this.wrapFee = 0,
    this.customer,
  });

  /// An order from the back end.
  factory Order.live({
    required String rowId,
    required int number,
    required City city,
    required OrderStage stage,
    required int total,
    required DeliverySlot slot,
    required String handOverCode,
    required DateTime placedAt,
    required List<OrderLine> lines,
    DateTime? deliveredAt,
    bool returnBooked = false,
    int credit = 0,
    int deliveryFee = 0,
    int wrapFee = 0,
    OrderCustomer? customer,
  }) {
    final bottle = stage == OrderStage.delivered && lines.any((l) => l.isFullBottle);
    final open = deliveredAt != null && DateTime.now().difference(deliveredAt) < const Duration(days: 14);
    return Order(
      id: 'ÀRÀ-$number',
      rowId: rowId,
      placedAt: placedAt,
      placedLabel: dayLabel(placedAt),
      summary: lines.map((l) => l.qty > 1 ? '${l.name} × ${l.qty}' : l.name).join(' + '),
      total: total,
      city: city,
      // 'Today' and 'Tomorrow' only make sense on the day the order was placed.
      slotLabel: dayLabel(placedAt) == 'Today' || slot == DeliverySlot.collect ? slot.titleFor(city) : 'Ordered ${dayLabel(placedAt)}',
      stage: stage,
      handOverCode: handOverCode,
      returnable: bottle && open && !returnBooked,
      returnWindowClosed: bottle && !open,
      returnBooked: returnBooked,
      lines: lines,
      credit: credit,
      deliveryFee: deliveryFee,
      wrapFee: wrapFee,
      customer: customer,
    );
  }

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
  final bool returnBooked;

  /// The order's row in the database; null for the design demo's sample orders.
  final String? rowId;
  final DateTime? placedAt;
  final List<OrderLine> lines;

  /// What makes [total] differ from the sum of [lines].
  final int credit, deliveryFee, wrapFee;
  final OrderCustomer? customer;

  Order withStage(OrderStage s) => Order(
        id: id,
        placedLabel: placedLabel,
        summary: summary,
        total: total,
        city: city,
        slotLabel: slotLabel,
        stage: s,
        handOverCode: handOverCode,
        returnable: returnable,
        returnWindowClosed: returnWindowClosed,
        returnBooked: returnBooked,
        rowId: rowId,
        placedAt: placedAt,
        lines: lines,
        credit: credit,
        deliveryFee: deliveryFee,
        wrapFee: wrapFee,
        customer: customer,
      );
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

  Map<String, dynamic> toJson() => {'serial': serial, 'scent': scentId, 'ml': volume.ml, 'batch': batch, 'filled': filled, 'first': firstVerified};
  factory Certificate.fromJson(Map<String, dynamic> j) => Certificate(
        serial: j['serial'] as String,
        scentId: j['scent'] as String,
        volume: Volume.values.firstWhere((v) => v.ml == j['ml']),
        batch: j['batch'] as String,
        filled: j['filled'] as String,
        firstVerified: j['first'] as String,
      );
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

