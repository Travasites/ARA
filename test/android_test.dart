import 'package:ara_app/features/arrival.dart';
import 'package:ara_app/features/bag.dart';
import 'package:ara_app/features/verify.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_helpers.dart';

/// A 360 × 740 Android phone with its keyboard up: the field being typed in stays in view.
void main() {
  final android = TargetPlatformVariant.only(TargetPlatform.android);
  const keyboard = 300.0;

  Future<void> typeIn(WidgetTester tester, Finder field, String text) async {
    await tester.ensureVisible(field);
    await settle(tester, frames: 4);
    await tester.tap(field);
    await settle(tester);
    tester.view.viewInsets = const FakeViewPadding(bottom: keyboard * 2);
    await settle(tester);
    await tester.enterText(field, text);
    await settle(tester);
    final box = tester.getRect(field);
    expect(box.bottom, lessThanOrEqualTo(Phone.android.size.height - keyboard), reason: 'the keyboard covers the field');
    expect(box.top, greaterThanOrEqualTo(Phone.android.top), reason: 'the field is pushed off the top');
    expect(tester.takeException(), isNull);
  }

  for (final scale in [1.0, 1.3]) {
    testWidgets('Sign in at ${scale}x text', variant: android, (tester) async {
      await pumpScreen(tester, const SignInScreen(), phone: Phone.android, textScale: scale);
      await typeIn(tester, find.byType(TextField), '8030000000');
    });

    testWidgets('Sign in code at ${scale}x text', variant: android, (tester) async {
      await pumpScreen(tester, const SignInScreen(), phone: Phone.android, textScale: scale);
      await tester.enterText(find.byType(TextField), '8030000000');
      await tester.tap(find.text('SEND CODE'));
      await settle(tester);
      await typeIn(tester, find.byType(TextField).last, '123');
    });

    testWidgets('Verify by code at ${scale}x text', variant: android, (tester) async {
      await pumpScreen(tester, const VerifyCodeScreen(), phone: Phone.android, textScale: scale);
      await typeIn(tester, find.byType(TextField), 'AR7KQ2M9');
    });

    testWidgets('Gift note at ${scale}x text', variant: android, (tester) async {
      await pumpScreen(tester, const GiftScreen(), phone: Phone.android, textScale: scale);
      await typeIn(tester, find.byType(TextField).first, 'Happy birthday, Tolu. Wear it when the city lights up, and think of Lagos.');
    });

    testWidgets('Gift card or code at ${scale}x text', variant: android, (tester) async {
      await pumpScreen(tester, const Scaffold(body: BagScreen()), phone: Phone.android, textScale: scale);
      await tester.scrollUntilVisible(find.text('Add a gift card or code'), 80, scrollable: find.byType(Scrollable).first);
      await settle(tester, frames: 4);
      await tester.tap(find.text('Add a gift card or code'));
      await settle(tester);
      await typeIn(tester, find.byType(TextField).last, 'ARA-GIFT-2026');
    });
  }
}
