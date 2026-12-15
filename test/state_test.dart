import 'package:ara_app/data/city.dart';
import 'package:ara_app/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('money', () {
    test('formats each city', () {
      expect(money(145000, City.lagos), '₦145,000');
      expect(money(1350, City.accra), 'GH₵1,350');
      expect(money(12500, City.nairobi), 'KSh 12,500');
      expect(money(-9500, City.lagos), '−₦9,500');
      expect(money(0, City.lagos), '₦0');
      expect(money(1234567, City.lagos), '₦1,234,567');
    });
  });

  group('bag maths', () {
    test('seeded bag applies the Èkó sample credit and free delivery (Lagos)', () {
      final s = AppState();
      expect(s.bagCount, 2);
      expect(s.subtotal, 145000 + 48000);
      expect(s.creditApplied, 9500);
      expect(s.deliveryFee, 0);
      expect(s.total, 183500);
    });

    test('credit needs a full bottle of the same scent', () {
      final s = AppState(seed: false);
      s.addBottle('eko', Volume.ml2);
      s.addBottle('eko', Volume.ml2);
      expect(s.bagCount, 2, reason: 'same item merges');
      s.placeOrder();
      expect(s.credits.length, 1);
      s.addBottle('zobo', Volume.ml50);
      expect(s.creditApplied, 0);
      s.addBottle('eko', Volume.ml50);
      expect(s.creditApplied, 9500);
    });

    test('delivery fee below the threshold, free when collecting', () {
      final s = AppState(seed: false)..addBottle('harbour', Volume.ml10);
      expect(s.deliveryFee, City.lagos.deliveryFee);
      s.setSlot(DeliverySlot.collect);
      expect(s.deliveryFee, 0);
    });

    test('switching city reprices the bag and resets payment order', () {
      final s = AppState();
      s.setPayment(1);
      s.setCity(City.nairobi);
      expect(s.subtotal, 12500 + 4200);
      expect(s.paymentIndex, 0);
      expect(s.payMethod.title, 'M-Pesa');
    });

    test('paid wrap adds the city fee', () {
      final s = AppState();
      final before = s.total;
      s.updateGift(s.gift.copyWith(enabled: true, wrap: GiftWrap.laterite));
      expect(s.total, before + City.lagos.paidWrap);
    });

    test('placing an order clears the bag and creates the discovery credit', () {
      final s = AppState();
      final o = s.placeOrder();
      expect(o.id, 'ÀRÀ-10482');
      expect(s.bagEmpty, isTrue);
      expect(s.activeOrder, isNotNull);
      expect(s.credits.any((c) => c.scentId == null), isTrue, reason: 'discovery set credit');
      expect(s.credits.any((c) => c.scentId == 'eko'), isFalse, reason: 'used credit is consumed');
    });
  });

  group('verification', () {
    test('accepts the serial with or without the accent and dash', () {
      final s = AppState();
      expect(s.verifySerial('ÀR7K-Q2M9').outcome, VerifyOutcome.genuineFirst);
      expect(s.verifySerial('ar7kq2m9').outcome, VerifyOutcome.genuineFirst);
      expect(s.verifySerial('AR3P-X8L1').outcome, VerifyOutcome.seenElsewhere);
      expect(s.verifySerial('ABCD').outcome, VerifyOutcome.notRecognised);
    });

    test('a saved certificate verifies as yours next time', () {
      final s = AppState();
      final r = s.verifySerial('AR7K-Q2M9');
      s.saveCertificate(r.certificate!);
      expect(s.verifySerial('AR7K-Q2M9').outcome, VerifyOutcome.genuineAgain);
    });
  });

  group('discovery set and finder', () {
    test('picks stop at six; fill tops up', () {
      final s = AppState();
      expect(s.discoveryPicks.length, 4);
      s.fillPicks();
      expect(s.discoveryPicks.length, 6);
      s.togglePick('eko');
      expect(s.discoveryPicks.length, 5);
    });

    test('finder answers respect the per-question maximum', () {
      final s = AppState(seed: false);
      s.toggleAnswer(0, 'fresh');
      s.toggleAnswer(0, 'floral');
      s.toggleAnswer(0, 'green');
      expect(s.answers(0), {'floral', 'green'});
      s.toggleAnswer(1, 'not');
      s.toggleAnswer(1, 'sweet');
      expect(s.answers(1), {'sweet'});
    });

    test('fresh daytime answers rank Harbour Salt first', () {
      final s = AppState();
      final m = s.finderMatches();
      expect(m.length, 3);
      expect(m.first.scent.id, 'harbour');
      expect(m.first.percent, inInclusiveRange(68, 94));
    });
  });
}
