import 'package:ara_app/app/ara_app.dart';
import 'package:ara_app/app/shell.dart';
import 'package:ara_app/data/city.dart';
import 'package:ara_app/features/arrival.dart';
import 'package:ara_app/features/business/business_screen.dart';
import 'package:ara_app/features/checkout.dart';
import 'package:ara_app/features/me.dart';
import 'package:ara_app/services/services.dart';
import 'package:ara_app/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';
import 'test_helpers.dart';

/// The app on a back end: sign-in, ordering, the business view, and failures.
void main() {
  late FakeBackend back;
  late MemoryStore store;
  setUp(() {
    back = FakeBackend();
    store = MemoryStore();
  });
  tearDown(Stock.clear);

  Future<AppState> start({String? as}) async {
    if (as != null) back.signedIn = back.people[as]!.$2;
    final s = AppState(services: back.services, store: store)..setFlag('app.reduceMotion', true);
    addTearDown(s.dispose);
    await s.start();
    return s;
  }

  Future<void> signIn(WidgetTester t, String email, String password) async {
    await t.enterText(find.byType(TextField).first, email);
    await t.enterText(find.byType(TextField).last, password);
    await t.tap(find.text('SIGN IN'));
    await settle(t);
  }

  group('accounts', () {
    testWidgets('a wrong password says so; the right one opens the app', (t) async {
      final s = await start();
      await pumpScreen(t, const SignInScreen(), state: s);
      await signIn(t, 'ann@example.com', 'nope');
      expect(find.text(AraProblem.wrongPassword.message), findsOneWidget);
      expect(s.signedIn, isFalse);
      await signIn(t, 'ann@example.com', 'password1');
      expect(find.byType(AraTabBar), findsOneWidget);
      expect(s.displayName, 'Ann Bello');
      expect(s.initials, 'AB');
    });

    testWidgets('creating an account checks the form, then signs in', (t) async {
      final s = await start();
      await pumpScreen(t, const SignInScreen(), state: s);
      await t.tap(find.text('Create an account'));
      await settle(t);
      await t.enterText(find.byType(TextField).at(0), 'New Person');
      await t.enterText(find.byType(TextField).at(1), 'new@example.com');
      await t.enterText(find.byType(TextField).at(2), 'short');
      await t.tap(find.text('CREATE ACCOUNT'));
      await settle(t);
      expect(find.text(AraProblem.weakPassword.message), findsOneWidget);
      await t.enterText(find.byType(TextField).at(2), 'long enough');
      await t.ensureVisible(find.text('CREATE ACCOUNT'));
      await t.tap(find.text('CREATE ACCOUNT'));
      await settle(t);
      expect(s.displayName, 'New Person');
    });

    testWidgets('when email must be confirmed, the screen says what to do', (t) async {
      back.confirmEmail = true;
      final s = await start();
      await pumpScreen(t, const SignInScreen(), state: s);
      await t.tap(find.text('Create an account'));
      await settle(t);
      await t.enterText(find.byType(TextField).at(0), 'New');
      await t.enterText(find.byType(TextField).at(1), 'new@example.com');
      await t.enterText(find.byType(TextField).at(2), 'long enough');
      await t.tap(find.text('CREATE ACCOUNT'));
      await settle(t);
      expect(find.textContaining('Open the link we sent to new@example.com'), findsOneWidget);
      expect(s.signedIn, isFalse);
    });

    test('signing out clears what the next person must not see', () async {
      final s = await start(as: 'ann@example.com');
      s
        ..addBottle('eko', Volume.ml50)
        ..toggleSaved('eko')
        ..saveCertificate(s.verifySerial('AR7K-Q2M9').certificate!);
      await s.signOut();
      expect(s.signedIn, isFalse);
      expect(s.bagEmpty, isTrue);
      expect(s.savedScents, isEmpty);
      expect(s.certificates, isEmpty);
      await s.saveNow();
      expect(store.data!['bag'], isEmpty);
    });

    test('one person never sees another person’s orders', () async {
      back.add('ann', 'Ann');
      final s = await start(as: 'ann@example.com');
      expect(s.activeOrders, hasLength(1));
      await s.signOut();
      await s.signIn('ben@example.com', 'password2');
      expect(s.activeOrders, isEmpty);
    });

    testWidgets('the shared demo account cannot be deleted', (t) async {
      final s = await start(as: 'demo@example.com');
      await pumpScreen(t, const SettingsScreen(), state: s);
      await scrollToEnd(t);
      expect(find.text('Design QA gallery'), findsNothing);
      await t.tap(find.text('Delete account'));
      await settle(t);
      await t.tap(find.text('Delete'));
      await settle(t);
      expect(find.text(AraProblem.demoLocked.message), findsOneWidget);
      expect(s.signedIn, isTrue);
    });
  });

  group('ordering', () {
    test('a new visitor starts with nothing made up', () async {
      final s = await start();
      expect([s.bagEmpty, s.pastOrders.isEmpty, s.certificates.isEmpty, s.credits.isEmpty], everyElement(isTrue));
    });

    test('the bag, wishlist and city are still there after reopening', () async {
      final s = await start();
      s
        ..setCity(City.accra)
        ..addBottle('eko', Volume.ml50)
        ..addDiscoverySet(['eko', 'zobo'])
        ..toggleSaved('rain');
      await s.saveNow();
      final again = await start();
      expect(again.city, City.accra);
      expect(again.bag.map((l) => l.itemId), ['eko-50', discoverySetId]);
      expect(again.bag.last.picks, ['eko', 'zobo']);
      expect(again.isSaved('rain'), isTrue);
    });

    testWidgets('a guest signs in at checkout, adds an address, and orders', (t) async {
      final s = await start();
      s
        ..addBottle('eko', Volume.ml50)
        ..tab.value = 2;
      await pumpScreen(t, const TabShell(), state: s);
      await t.tap(find.textContaining('CHECKOUT'));
      await settle(t);
      await signIn(t, 'ben@example.com', 'password2');
      expect(find.text('No address yet'), findsOneWidget);
      await t.tap(find.text('CONTINUE TO PAYMENT'));
      await settle(t);
      await t.enterText(find.byType(TextField).at(find.byType(TextField).evaluate().length - 3), '5 Marina Road, Lagos');
      await t.ensureVisible(find.text('SAVE ADDRESS'));
      await settle(t);
      await t.tap(find.text('SAVE ADDRESS'));
      await settle(t);
      await t.tap(find.text('REVIEW ORDER'));
      await settle(t);
      await t.tap(find.textContaining('PAY ₦145,000'));
      await settle(t);
      expect(find.textContaining('Don’t send money'), findsOneWidget);
      await t.tap(find.text("I'VE SENT THE MONEY"));
      await settle(t);
      expect(find.text('Sealed and on its way'), findsOneWidget);
      expect(back.table.single.$1, 'ben');
      expect(s.bagEmpty, isTrue);
    });

    test('a lost answer does not order twice, and the bag is kept', () async {
      final s = await start(as: 'ann@example.com');
      s.addBottle('eko', Volume.ml50);
      back.loseAnswer = true;
      await expectLater(s.submitOrder(), throwsA(isA<AraFailure>()));
      expect(s.bagCount, 1);
      expect(s.offline, isTrue);
      final o = await s.submitOrder();
      expect(back.table, hasLength(1));
      expect(o.rowId, back.table.single.$2.rowId);
      expect(s.offline, isFalse);
    });

    test('a changed price refreshes the total and keeps the bag', () async {
      final s = await start(as: 'ann@example.com');
      s.addBottle('eko', Volume.ml50);
      expect(s.total, 145000);
      back
        ..refuseOrder = AraProblem.priceChanged
        ..eko50 = {City.lagos: 150000, City.accra: 1, City.nairobi: 1};
      await expectLater(s.submitOrder(), throwsA(isA<AraFailure>()));
      expect(s.total, 150000);
      expect(s.placing, isFalse);
    });
  });

  group('loading, empty, error and offline', () {
    Future<void> showShop(WidgetTester t, AppState s) {
      s.tab.value = 1;
      return pumpScreen(t, const TabShell(), state: s);
    }

    testWidgets('the shop explains being offline and recovers', (t) async {
      back.offline = true;
      final s = await start();
      await showShop(t, s);
      expect(find.text('No connection'), findsOneWidget);
      back.offline = false;
      await t.ensureVisible(find.text('TRY AGAIN'));
      await t.tap(find.text('TRY AGAIN'));
      await settle(t);
      expect(find.text('No connection'), findsNothing);
      expect(find.text('Èkó Dusk'), findsWidgets);
    });

    testWidgets('the shop explains an error', (t) async {
      back.broken = true;
      await showShop(t, await start());
      expect(find.text('We couldn’t load the shop'), findsOneWidget);
    });

    testWidgets('orders: loading, then empty', (t) async {
      final s = AppState(services: back.services)..setFlag('app.reduceMotion', true);
      addTearDown(s.dispose);
      await pumpScreen(t, const OrdersScreen(), state: s);
      expect(find.bySemanticsLabel('Loading orders'), findsOneWidget);
      back.signedIn = back.people['ann@example.com']!.$2;
      await s.start();
      await settle(t);
      expect(find.textContaining('No active orders'), findsOneWidget);
    });

    testWidgets('orders: error', (t) async {
      back.broken = true;
      final s = await start(as: 'ann@example.com');
      await pumpScreen(t, const OrdersScreen(), state: s);
      expect(find.text('We couldn’t load your orders'), findsOneWidget);
    });
  });

  group('business view', () {
    testWidgets('a visitor opens it in one tap and moves an order along', (t) async {
      back
        ..add('ann', 'Ann Bello')
        ..add('ben', 'Ben', stage: OrderStage.delivered);
      final s = await start();
      await pumpScreen(t, const SignInScreen(), state: s);
      await scrollToEnd(t);
      await t.tap(find.text('See the business side'));
      await settle(t);
      expect(find.text('1 new order'), findsOneWidget);
      await t.tap(find.text('Ann Bello'));
      await settle(t);
      await t.tap(find.text('MARK AS PACKED'));
      await settle(t);
      expect(back.table.first.$2.stage, OrderStage.packed);
      expect(find.text('HAND TO RIDER'), findsOneWidget);
    });

    testWidgets('the customer sees the new stage without reloading', (t) async {
      back.add('ann', 'Ann');
      final s = await start(as: 'ann@example.com');
      await pumpScreen(t, const TrackingScreen(), state: s);
      expect(find.text('Getting your order ready'), findsOneWidget);
      await back.moveTo('row-10482', OrderStage.withRider);
      await settle(t);
      expect(find.textContaining('Arriving in'), findsOneWidget);
    });

    for (final (name, set, text) in [
      ('empty', (FakeBackend b) {}, 'No orders yet'),
      ('error', (FakeBackend b) => b.broken = true, 'We couldn’t load the orders'),
      ('offline', (FakeBackend b) => b.offline = true, 'We couldn’t load orders while you’re offline'),
    ]) {
      testWidgets(name, (t) async {
        final s = await start(as: 'owner@example.com');
        set(back);
        await pumpScreen(t, const BusinessScreen(), state: s);
        expect(find.text(text), findsOneWidget);
      });
    }

    testWidgets('customers have no way in', (t) async {
      final s = await start(as: 'ann@example.com');
      s.tab.value = 3;
      await pumpScreen(t, const TabShell(), state: s);
      expect(find.text('Business orders', skipOffstage: false), findsNothing);
    });
  });

  // Very long names and addresses, large text and a small phone, on every new screen.
  final long = 'Oluwaseun-Adébáyọ̀ ' * 12;
  for (final (phone, scale) in [(Phone.iPhoneSe, 1.0), (Phone.iPhoneSe, 2.0), (Phone.android, 1.3)]) {
    testWidgets('long text fits on ${phone.label} at ${scale}x', (t) async {
      back.people['long@example.com'] = ('p', Account(id: 'long', name: long, phone: '1' * 30, address: long, landmark: long, isOwner: true, isDemo: false));
      back
        ..add('long', long, summary: long, total: 999999999)
        ..add('long', long, summary: long, stage: OrderStage.delivered);
      final s = await start(as: 'long@example.com');
      s.tab.value = 3;
      for (final screen in [
        const SignInScreen(),
        const SignInScreen(returnAfter: true),
        const TabShell(),
        const DeliveryScreen(),
        const Scaffold(body: AddressSheet()),
        const ReviewScreen(),
        const TrackingScreen(),
        const OrdersScreen(),
        const BusinessScreen(),
      ]) {
        await t.pumpWidget(const SizedBox());
        await pumpScreen(t, screen, state: s, phone: phone, textScale: scale);
        await scrollToEnd(t);
        expect(t.takeException(), isNull, reason: '${screen.runtimeType}');
      }
      await t.tap(find.textContaining('ÀRÀ-10483').last, warnIfMissed: false);
      await settle(t);
      await scrollToEnd(t);
      expect(t.takeException(), isNull, reason: 'BusinessOrderScreen');
    });
  }

  for (final size in const [Size(360, 640), Size(820, 1180), Size(1440, 900)]) {
    testWidgets('fits a ${size.width.toInt()} px wide window', (t) async {
      t.view
        ..devicePixelRatio = 1
        ..physicalSize = size;
      addTearDown(t.view.reset);
      final s = await start(as: 'ann@example.com');
      await t.pumpWidget(AraApp(state: s, home: const TabShell()));
      await settle(t);
      expect(t.takeException(), isNull);
      final width = t.getSize(find.byType(TabShell)).width;
      expect(width, size.width > 600 ? WideFrame.maxWidth : size.width);
    });
  }
}
