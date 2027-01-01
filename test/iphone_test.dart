import 'package:ara_app/app/shell.dart';
import 'package:ara_app/features/arrival.dart';
import 'package:ara_app/features/me.dart';
import 'package:ara_app/features/product.dart';
import 'package:ara_app/state/app_state.dart';
import 'package:ara_app/theme/ara_theme.dart';
import 'package:ara_app/ui/widgets/kit.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoAlertDialog;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_helpers.dart';

/// What iPhone users notice: bounce, no ripples, the system alert, swipe-back, safe areas and touch sizes.
void main() {
  final iOS = TargetPlatformVariant.only(TargetPlatform.iOS);
  final android = TargetPlatformVariant.only(TargetPlatform.android);

  group('scrolling', () {
    Future<double> pullDown(WidgetTester tester) async {
      await pumpScreen(tester, const SettingsScreen());
      final g = await tester.startGesture(const Offset(200, 400));
      for (var i = 0; i < 6; i++) {
        await g.moveBy(const Offset(0, 30));
        await tester.pump(const Duration(milliseconds: 16));
      }
      final pixels = mainList(tester)!.pixels;
      await g.up();
      await settle(tester);
      return pixels;
    }

    testWidgets('lists bounce on iPhone and settle back', variant: iOS, (tester) async {
      expect(await pullDown(tester), lessThan(0));
      expect(mainList(tester)!.pixels, closeTo(0, 0.5));
    });

    testWidgets('lists do not bounce on Android', variant: android, (tester) async {
      expect(await pullDown(tester), 0);
    });

    testWidgets('dragging a form puts the keyboard away', variant: iOS, (tester) async {
      await pumpScreen(tester, const SignInScreen(), phone: Phone.iPhoneSe);
      await tester.tap(find.byType(TextField).first);
      await settle(tester);
      expect(tester.testTextInput.isVisible, isTrue);
      await tester.drag(find.byType(ListView), const Offset(0, -120));
      await settle(tester);
      expect(tester.testTextInput.isVisible, isFalse);
    });
  });

  testWidgets('nothing ripples on iPhone', variant: iOS, (tester) async {
    await pumpScreen(tester, const SettingsScreen());
    expect(Theme.of(tester.element(find.byType(SettingsScreen))).splashFactory, NoSplash.splashFactory);
    expect(find.byWidgetPredicate((w) => w is InkResponse && w.splashFactory != null && w.splashFactory != NoSplash.splashFactory), findsNothing);
  });

  group('delete account', () {
    Future<AppState> open(WidgetTester tester) async {
      final state = testState()..signIn();
      await pumpScreen(tester, const SettingsScreen(), state: state);
      await scrollToEnd(tester);
      await tester.tap(find.text('Delete account'));
      await settle(tester);
      return state;
    }

    testWidgets('shows the system alert on iPhone; keeping the account changes nothing', variant: iOS, (tester) async {
      final state = await open(tester);
      expect(find.byType(CupertinoAlertDialog), findsOneWidget);
      await tester.tap(find.text('Keep account'));
      await settle(tester);
      expect(find.byType(CupertinoAlertDialog), findsNothing);
      expect(state.signedIn, isTrue);
    });

    testWidgets('signs out when confirmed', variant: iOS, (tester) async {
      final state = await open(tester);
      await tester.tap(find.text('Delete'));
      await settle(tester);
      expect(state.signedIn, isFalse);
    });

    testWidgets('shows the ÀRÀ card on Android', variant: android, (tester) async {
      await open(tester);
      expect(find.byType(CupertinoAlertDialog), findsNothing);
      expect(find.byWidgetPredicate((w) => w is AlertDialog), findsOneWidget); // .adaptive builds a subclass
    });
  });

  group('swipe back from the left edge', () {
    Future<void> openSignIn(WidgetTester tester, AppState state) async {
      await pumpScreen(tester, const WelcomeScreen(), state: state);
      await tester.tap(find.textContaining('CONTINUE IN'));
      await settle(tester);
      expect(find.byType(SignInScreen), findsOneWidget);
    }

    Future<void> swipe(WidgetTester tester) async {
      final g = await tester.startGesture(const Offset(4, 400));
      for (var i = 0; i < 10; i++) {
        await g.moveBy(const Offset(32, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await g.up();
      await settle(tester);
    }

    for (final reduced in [false, true]) {
      testWidgets('works with Reduce motion ${reduced ? 'on' : 'off'}', variant: iOS, (tester) async {
        await openSignIn(tester, AppState()..setFlag('app.reduceMotion', reduced));
        await swipe(tester);
        expect(find.byType(SignInScreen), findsNothing);
        expect(find.byType(WelcomeScreen), findsOneWidget);
      });
    }

    testWidgets('is an iPhone gesture: Android keeps the ÀRÀ fade', variant: android, (tester) async {
      await openSignIn(tester, testState());
      await swipe(tester);
      expect(find.byType(SignInScreen), findsOneWidget);
    });
  });

  group('status bar', () {
    // iPhone reads the brightness behind the status bar: dark behind means light text.
    Brightness? behind() => SystemChrome.latestStyle?.statusBarBrightness;

    testWidgets('is light over indigo and dark over ivory', variant: iOS, (tester) async {
      await pumpScreen(tester, const SplashScreen());
      expect(behind(), Brightness.dark);
      await tester.tap(find.text('ENTER THE MAISON'));
      await settle(tester);
      expect(behind(), Brightness.light);
    });

    testWidgets('turns dark when the indigo header on Me scrolls away', variant: iOS, (tester) async {
      final state = testState()..tab.value = 3;
      await pumpScreen(tester, const TabShell(), state: state, phone: Phone.iPhoneSe);
      expect(behind(), Brightness.dark);
      await scrollToEnd(tester);
      expect(behind(), Brightness.light);
    });
  });

  group('safe areas', () {
    testWidgets('headers clear the Dynamic Island', variant: iOS, (tester) async {
      await pumpScreen(tester, const SettingsScreen());
      expect(tester.getTopLeft(find.byType(AraTopBar)).dy, greaterThanOrEqualTo(Phone.iPhone16Pro.top));
    });

    testWidgets('lists run under the home indicator and end above it', variant: iOS, (tester) async {
      await pumpScreen(tester, const SettingsScreen());
      expect(tester.getBottomLeft(find.byType(ListView)).dy, Phone.iPhone16Pro.size.height);
      await scrollToEnd(tester);
      final last = tester.getBottomLeft(find.text('ÀRÀ 1.0.0')).dy;
      expect(last, lessThanOrEqualTo(Phone.iPhone16Pro.size.height - Phone.iPhone16Pro.bottom));
    });

    testWidgets('sticky buttons sit above the home indicator', variant: iOS, (tester) async {
      await pumpScreen(tester, const ProductScreen(scentId: 'eko'));
      final bottom = tester.getBottomLeft(find.byType(StickyBar)).dy;
      expect(bottom, Phone.iPhone16Pro.size.height);
      expect(tester.getBottomLeft(find.widgetWithText(AraButton, 'SAMPLE')).dy, lessThanOrEqualTo(bottom - Phone.iPhone16Pro.bottom));
    });
  });

  group('everything tappable is at least 44 × 44', () {
    for (final MapEntry(key: name, value: build) in allScreens.entries) {
      testWidgets(name, variant: iOS, (tester) async {
        final semantics = tester.ensureSemantics();
        final state = testState();
        await pumpScreen(tester, build(state), state: state);
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        semantics.dispose();
      });
    }
  });

  testWidgets('screen readers get Back on its own, not merged with the page title', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpScreen(tester, const WelcomeScreen());
    await tester.tap(find.textContaining('CONTINUE IN'));
    await settle(tester);
    expect(tester.getSize(find.bySemanticsLabel('Back')), const Size(44, 44));
    expect(tester.getSemantics(find.bySemanticsLabel('Back')).rect.size, const Size(44, 44));
    semantics.dispose();
  });

  for (final reduced in [false, true]) {
    testWidgets('a guest can sign in from Me and land back in the app, Reduce motion ${reduced ? 'on' : 'off'}', variant: iOS, (tester) async {
      final state = AppState()
        ..setFlag('app.reduceMotion', reduced)
        ..tab.value = 3;
      await pumpScreen(tester, const TabShell(), state: state);
      await tester.tap(find.text('Sign in to follow your orders'));
      await settle(tester);
      await tester.enterText(find.byType(TextField).first, 'tolu@example.com');
      await tester.enterText(find.byType(TextField).last, 'password1');
      await tester.tap(find.text('SIGN IN'));
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.byType(AraTabBar), findsOneWidget);
      expect(state.signedIn, isTrue);
    });
  }

  testWidgets('the added-to-bag toast leaves by itself', variant: iOS, (tester) async {
    await pumpScreen(tester, const ProductScreen(scentId: 'eko'));
    await tester.tap(find.textContaining('ADD TO BAG'));
    await settle(tester);
    expect(find.text('View bag'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    expect(find.text('View bag'), findsNothing);
  });

  testWidgets('text follows the phone up to 200%, and tab labels stop at 130%', variant: iOS, (tester) async {
    await pumpScreen(tester, const TabShell(), textScale: 3);
    double scaleAt(Finder f) => MediaQuery.textScalerOf(tester.element(f)).scale(10) / 10;
    expect(scaleAt(find.text('The collection', skipOffstage: false).first), closeTo(2, 0.01));
    expect(scaleAt(find.descendant(of: find.byType(AraTabBar), matching: find.text('Maison'))), closeTo(1.3, 0.01));
    expect(araTheme(TargetPlatform.iOS).platform, TargetPlatform.iOS);
  });
}
