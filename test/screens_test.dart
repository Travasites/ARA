import 'package:ara_app/app/shell.dart';
import 'package:ara_app/data/city.dart';
import 'package:ara_app/features/arrival.dart';
import 'package:ara_app/features/bag.dart';
import 'package:ara_app/features/checkout.dart';
import 'package:ara_app/features/discover.dart';
import 'package:ara_app/features/maison.dart';
import 'package:ara_app/features/me.dart';
import 'package:ara_app/features/product.dart';
import 'package:ara_app/features/qa_gallery.dart';
import 'package:ara_app/features/shop.dart';
import 'package:ara_app/features/states.dart';
import 'package:ara_app/features/verify.dart';
import 'package:ara_app/state/app_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

/// Every screen renders at 390 × 844 without layout overflow or exceptions,
/// in each city (prices and payment copy change length per city).
void main() {
  final order = Order(
    id: 'ÀRÀ-10482',
    placedLabel: 'Today',
    summary: 'Èkó Dusk 50 ml + Discovery set',
    total: 183500,
    city: City.lagos,
    slotLabel: 'Today, 4–8 pm',
    stage: OrderStage.withRider,
    handOverCode: '4827',
  );

  final screens = <String, Widget Function(AppState)>{
    'Splash': (_) => const SplashScreen(),
    'Welcome': (_) => const WelcomeScreen(),
    'Sign in': (_) => const SignInScreen(),
    'Tab shell': (_) => const TabShell(),
    'Home': (_) => const Scaffold(body: HomeScreen()),
    'Story': (_) => const StoryScreen(),
    'Collection': (_) => const Scaffold(body: CollectionScreen()),
    'Search': (_) => const SearchScreen(initial: 'fresh'),
    'Product': (_) => const ProductScreen(scentId: 'eko'),
    'Product sold-out size': (_) => const ProductScreen(scentId: 'shea'),
    'Notes': (_) => const NotesScreen(scentId: 'kola'),
    'Reviews': (_) => const ReviewsScreen(scentId: 'eko'),
    'Discovery set': (_) => const DiscoverySetScreen(),
    'Finder': (_) => const FinderScreen(startAt: 2),
    'Finder results': (_) => const FinderResultsScreen(),
    'Certificate': (s) => CertificateScreen(result: s.verifySerial('AR7K-Q2M9')),
    'Certificate seen elsewhere': (s) => CertificateScreen(result: s.verifySerial('AR3P-X8L1')),
    'Certificate not recognised': (s) => CertificateScreen(result: s.verifySerial('nope')),
    'Verify by code': (_) => const VerifyCodeScreen(),
    'Bag': (_) => const Scaffold(body: BagScreen()),
    'Gift': (_) => const GiftScreen(),
    'Delivery': (_) => const DeliveryScreen(),
    'Payment': (_) => const PaymentScreen(),
    'Pay by transfer': (s) {
      s.openTransferWindow();
      return const PayTransferScreen();
    },
    'Approve on phone': (_) => const PayPhoneScreen(),
    'Review': (_) => const ReviewScreen(),
    'Confirmed': (_) => ConfirmedScreen(order: order),
    'Tracking (none)': (_) => const TrackingScreen(),
    'Me': (_) => const Scaffold(body: MeScreen()),
    'Orders': (_) => const OrdersScreen(),
    'Wishlist': (_) => const WishlistScreen(),
    'Settings': (_) => const SettingsScreen(),
    'Empty bag': (_) => const Scaffold(body: SafeArea(child: EmptyBagState())),
    'Offline': (_) => const Scaffold(body: SafeArea(child: OfflineState())),
    'Payment closed': (_) => const PaymentClosedScreen(),
    'Design QA': (_) => const DesignQaScreen(),
  };

  for (final city in City.values) {
    group(city.label, () {
      for (final MapEntry(key: name, value: build) in screens.entries) {
        testWidgets('$name renders cleanly', (tester) async {
          final state = AppState()
            ..setFlag('app.reduceMotion', true)
            ..setCity(city);
          await pumpScreen(tester, build(state), state: state);
          expect(tester.takeException(), isNull);
        });
      }
    });
  }

  testWidgets('Tracking with an active order renders cleanly', (tester) async {
    final state = AppState()..setFlag('app.reduceMotion', true);
    state.placeOrder();
    state.advanceActiveOrder();
    state.advanceActiveOrder();
    await pumpScreen(tester, const TrackingScreen(), state: state);
    expect(find.textContaining('Arriving in'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Seal scan finds the demo serial and opens the certificate', (tester) async {
    await pumpScreen(tester, const SealScanScreen());
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Genuine ÀRÀ'), findsOneWidget);
  });

  testWidgets('Checkout by transfer ends on Order confirmed', (tester) async {
    final state = await pumpScreen(tester, const TabShell());
    state.tab.value = 2;
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.textContaining('CHECKOUT'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('CONTINUE TO PAYMENT'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('REVIEW ORDER'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.textContaining('PAY ₦183,500'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Transfer exactly ₦183,500'), findsOneWidget);
    await tester.tap(find.text("I'VE SENT THE MONEY"));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Sealed and on its way'), findsOneWidget);
    expect(state.bagEmpty, isTrue);
  });
}
