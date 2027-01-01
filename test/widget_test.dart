import 'dart:io';

import 'package:ara_app/ui/art/art.dart';
import 'package:ara_app/features/shop.dart';
import 'package:ara_app/features/me.dart';
import 'package:ara_app/data/city.dart';
import 'package:ara_app/data/catalog.dart';
import 'package:ara_app/app/ara_app.dart';
import 'package:ara_app/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('app boots to the splash and enters the welcome screen', (tester) async {
    await tester.pumpWidget(AraApp(state: testState()));
    await settle(tester);
    expect(find.text('ÀRÀ'), findsWidgets);
    await tester.tap(find.text('ENTER THE MAISON'));
    await settle(tester);
    expect(find.text('Where should we\ndeliver your scent?'), findsOneWidget);
  });

  test('the size filter hides scents that are sold out in that size', () {
    final soldOut = catalog.where((s) => s.soldOut.isNotEmpty).first;
    final size = Volume.values.firstWhere((v) => soldOut.soldOut.contains(v.label));
    expect(ShopFilter(sizes: {size}).matches(soldOut), isFalse);
    expect(const ShopFilter().matches(soldOut), isTrue);
  });

  test('every material has a photo, and every scent a bottle', () {
    for (final s in catalog) {
      expect(File(AraBottle.asset(s.id)).existsSync(), isTrue, reason: s.id);
      for (final m in [...s.top, ...s.heart, ...s.base]) {
        expect(File('assets/photos/${m.photo}.webp').existsSync(), isTrue, reason: m.photo);
      }
    }
  });

  testWidgets('concierge answers open and close', (tester) async {
    await pumpScreen(tester, Builder(builder: (context) => Scaffold(body: TextButton(onPressed: () => showConcierge(context), child: const Text('Ask')))));
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Yes, until you place'), findsOneWidget);
    await tester.tap(find.text('Can I return a bottle?'));
    await tester.pumpAndSettle();
    expect(find.textContaining('within 14 days if'), findsOneWidget);
    expect(find.textContaining('Yes, until you place'), findsNothing);
  });

  test('same-day delivery closes at 2 pm in Lagos', () {
    final before = City.clock;
    addTearDown(() => City.clock = before);
    City.clock = () => DateTime.utc(2027, 1, 4, 12, 59);
    expect(City.lagos.fastestSlot, 'Today, 4–8 pm');
    City.clock = () => DateTime.utc(2027, 1, 4, 13);
    expect(City.lagos.fastestSlot, 'Tomorrow, 10 am – 6 pm');
    expect(DeliverySlot.fastest.detailFor(City.lagos), 'Next-day delivery');
    expect(City.lagos.productDelivery, isNot(contains('today, 4')));
  });
}
