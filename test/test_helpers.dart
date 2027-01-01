import 'package:ara_app/app/ara_app.dart';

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
import 'package:ara_app/app/shell.dart';
import 'package:ara_app/state/app_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Loads the real ÀRÀ fonts so text measures as it does in the app (the default test font is much
/// wider and would cause false overflows). Called once per test file by `flutter_test_config.dart`.
Future<void> loadAraFonts() async {
  City.clock = () => DateTime.utc(2027, 1, 4, 9); // 10 am in Lagos, so same-day delivery is open
  const families = {
    'BodoniModa': ['assets/fonts/BodoniModa-Variable.ttf', 'assets/fonts/BodoniModa-Italic-Variable.ttf'],
    'Manrope': ['assets/fonts/Manrope-Variable.ttf'],
    'AraSymbols': ['assets/fonts/AraSymbols-Variable.ttf'],
    'AraSymbolsSerif': ['assets/fonts/AraSymbolsSerif.ttf'],
  };
  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    for (final f in entry.value) {
      loader.addFont(rootBundle.load(f));
    }
    await loader.load();
  }
}

/// The phones every screen is checked on: logical size, status bar and home indicator.
enum Phone {
  iPhoneSe('iPhone SE', Size(375, 667), top: 20),
  iPhone16Pro('iPhone 16 Pro', Size(402, 874), top: 62, bottom: 34),
  iPhone16ProMax('iPhone 16 Pro Max', Size(440, 956), top: 62, bottom: 34),
  android('Android 360', Size(360, 740), top: 24, bottom: 24, platform: TargetPlatform.android);

  const Phone(this.label, this.size, {required this.top, this.bottom = 0, this.platform = TargetPlatform.iOS});
  final String label;
  final Size size;
  final double top;
  final double bottom;
  final TargetPlatform platform;
}

/// App state for tests: Reduce motion on, so looping animations and stagger timers stay off.
AppState testState({City city = City.lagos}) => AppState()
  ..setFlag('app.reduceMotion', true)
  ..setCity(city);

/// Pumps [home] on a simulated [phone] at [textScale]. Pass [state] to set up a bag, order or city first.
Future<AppState> pumpScreen(
  WidgetTester tester,
  Widget home, {
  Phone phone = Phone.iPhone16Pro,
  double textScale = 1,
  AppState? state,
}) async {
  const ratio = 2.0;
  tester.view
    ..devicePixelRatio = ratio
    ..physicalSize = phone.size * ratio
    ..padding = FakeViewPadding(top: phone.top * ratio, bottom: phone.bottom * ratio)
    ..viewPadding = FakeViewPadding(top: phone.top * ratio, bottom: phone.bottom * ratio);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final s = state ?? testState();
  await tester.pumpWidget(AraApp(state: s, home: home));
  await settle(tester);
  return s;
}

/// Pumps a fixed number of frames (about 1.5 s). `pumpAndSettle` would never return: some animations loop.
/// More than one frame is needed after a tap: Flutter keeps a new page offstage for its first frame.
Future<void> settle(WidgetTester tester, {int frames = 15}) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// The main vertical list on the screen now in front, if it has one.
ScrollPosition? mainList(WidgetTester tester) {
  for (final e in find.byType(Scrollable).hitTestable().evaluate()) {
    final s = (e as StatefulElement).state as ScrollableState;
    if (s.position.axis == Axis.vertical && s.position.maxScrollExtent > 0) return s.position;
  }
  return null;
}

/// Scrolls the main list to its end in steps. Lists only build what is near the screen,
/// so layout problems further down don't show until they are scrolled to.
Future<void> scrollToEnd(WidgetTester tester) async {
  final list = mainList(tester);
  if (list == null) return;
  while (list.pixels < list.maxScrollExtent) {
    list.jumpTo((list.pixels + 300).clamp(0, list.maxScrollExtent).toDouble());
    await settle(tester, frames: 4);
  }
}

final demoOrder = Order(
  id: 'ÀRÀ-10482',
  placedLabel: 'Today',
  summary: 'Èkó Dusk 50 ml + Discovery set',
  total: 183500,
  city: City.lagos,
  slotLabel: 'Today, 4–8 pm',
  stage: OrderStage.withRider,
  handOverCode: '4827',
);

/// Every screen and state in the Design QA gallery, and the gallery itself.
final Map<String, Widget Function(AppState)> allScreens = {
  '01 Splash': (_) => const SplashScreen(),
  '02 Welcome & city': (_) => const WelcomeScreen(),
  '03 Sign in': (_) => const SignInScreen(),
  '04 Maison home': (_) => const TabShell(),
  '05 Story': (_) => const StoryScreen(),
  '06 Collection': (s) {
    s.tab.value = 1;
    return const TabShell();
  },
  '07 Filters': (_) => const Scaffold(body: SafeArea(child: FiltersSheet(initial: ShopFilter()))),
  '08 Search': (_) => const SearchScreen(initial: 'fresh'),
  '09 Product': (_) => const ProductScreen(scentId: 'eko'),
  '09b Product sold-out size': (_) => const ProductScreen(scentId: 'shea'),
  '10 Notes & materials': (_) => const NotesScreen(scentId: 'kola'),
  '11 Reviews': (_) => const ReviewsScreen(scentId: 'eko'),
  '12 Discovery set': (_) => const DiscoverySetScreen(),
  '13 Scent Finder': (_) => const FinderScreen(startAt: 2),
  '14 Finder results': (_) => const FinderResultsScreen(),
  '15 Seal scan': (_) => const SealScanScreen(autoFind: false),
  '16 Certificate': (s) => CertificateScreen(result: s.verifySerial('AR7K-Q2M9')),
  '16b Seen elsewhere': (s) => CertificateScreen(result: s.verifySerial('AR3P-X8L1')),
  '16c Not recognised': (s) => CertificateScreen(result: s.verifySerial('nope')),
  '17 Verify by code': (_) => const VerifyCodeScreen(),
  '18 Bag': (s) {
    s.tab.value = 2;
    return const TabShell();
  },
  '19 Gift wrap & note': (_) => const GiftScreen(),
  '20 Delivery': (_) => const DeliveryScreen(),
  '21 Payment': (_) => const PaymentScreen(),
  '22 Pay by transfer': (s) {
    s.openTransferWindow();
    return const PayTransferScreen();
  },
  '23 Approve on phone': (_) => const PayPhoneScreen(),
  '24 Order review': (_) => const ReviewScreen(),
  '25 Order confirmed': (_) => ConfirmedScreen(order: demoOrder),
  '26 Order tracking': (s) {
    s
      ..placeOrder()
      ..advanceActiveOrder()
      ..advanceActiveOrder();
    return const TrackingScreen();
  },
  '26b No order': (_) => const TrackingScreen(),
  '27 Me': (s) {
    s.tab.value = 3;
    return const TabShell();
  },
  '28 Orders & returns': (_) => const OrdersScreen(),
  '29 Wishlist & alerts': (_) => const WishlistScreen(),
  '30 Settings': (_) => const SettingsScreen(),
  '30 Privacy': (_) => const PrivacyScreen(),
  '30 Photo credits': (_) => const CreditsScreen(),
  '31 Empty bag': (s) {
    s.placeOrder();
    return const Scaffold(body: BagScreen());
  },
  '32 Loading': (_) => const Scaffold(body: SafeArea(child: SingleChildScrollView(child: CollectionSkeleton()))),
  '33 Offline': (s) {
    s.setFlag('qa.offline', true);
    return const Scaffold(body: BagScreen());
  },
  '34 Payment window closed': (_) => const PaymentClosedScreen(),
  '35 Design QA': (_) => const DesignQaScreen(),
};

