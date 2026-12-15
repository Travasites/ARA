import 'package:ara_app/app/shell.dart';
import 'package:ara_app/data/city.dart';
import 'package:ara_app/features/me.dart';
import 'package:ara_app/features/verify.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

/// Every screen renders without layout overflow or exceptions in each city
/// (prices and payment copy change length per city). Sizes and text scales: see smoke_test.dart.
void main() {
  for (final city in City.values) {
    group(city.label, () {
      for (final MapEntry(key: name, value: build) in allScreens.entries) {
        testWidgets('$name renders cleanly', (tester) async {
          final state = testState(city: city);
          await pumpScreen(tester, build(state), state: state);
          expect(tester.takeException(), isNull);
        });
      }
    });
  }

  testWidgets('Tracking with an active order renders cleanly', (tester) async {
    final state = testState();
    state.placeOrder();
    state.advanceActiveOrder();
    state.advanceActiveOrder();
    await pumpScreen(tester, const TrackingScreen(), state: state);
    expect(find.textContaining('Arriving in'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Seal scan finds the demo serial and opens the certificate', (tester) async {
    await pumpScreen(tester, const SealScanScreen());
    await settle(tester, frames: 30);
    await settle(tester);
    await settle(tester);
    expect(find.text('Genuine ÀRÀ'), findsOneWidget);
  });

  testWidgets('Checkout by transfer ends on Order confirmed', (tester) async {
    final state = await pumpScreen(tester, const TabShell());
    state.tab.value = 2;
    await settle(tester);
    await tester.tap(find.textContaining('CHECKOUT'));
    await settle(tester);
    await tester.tap(find.text('CONTINUE TO PAYMENT'));
    await settle(tester);
    await tester.tap(find.text('REVIEW ORDER'));
    await settle(tester);
    await tester.tap(find.textContaining('PAY ₦183,500'));
    await settle(tester);
    expect(find.text('Transfer exactly ₦183,500'), findsOneWidget);
    await tester.tap(find.text("I'VE SENT THE MONEY"));
    await settle(tester);
    expect(find.text('Sealed and on its way'), findsOneWidget);
    expect(state.bagEmpty, isTrue);
  });
}
