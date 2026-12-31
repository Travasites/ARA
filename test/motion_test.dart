import 'package:ara_app/app/ara_app.dart';
import 'package:ara_app/data/catalog.dart';
import 'package:ara_app/motion/bottle_turn.dart';
import 'package:ara_app/motion/signature.dart';
import 'package:ara_app/state/app_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The seven signature animations: each plays, comes to rest, and stands still under Reduce motion.
void main() {
  Future<void> stage(WidgetTester tester, Widget child, {required bool reduced}) async {
    final state = AppState()..setFlag('app.reduceMotion', reduced);
    await tester.pumpWidget(AraApp(state: state, home: Scaffold(body: Center(child: child))));
  }

  Future<void> run(WidgetTester tester, int ms) async {
    for (var t = 0; t < ms; t += 16) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  bool moving(WidgetTester tester) => tester.binding.transientCallbackCount > 0;

  for (final mode in SealMode.values) {
    testWidgets('seal ${mode.name} plays and rests', (tester) async {
      var done = 0;
      await stage(tester, SealReveal(mode: mode, onComplete: () => done++), reduced: false);
      await run(tester, 300);
      expect(moving(tester), isTrue);
      await run(tester, 1600);
      expect((moving(tester), done), (false, 1));
    });

    testWidgets('seal ${mode.name} is still under Reduce motion', (tester) async {
      var done = 0;
      await stage(tester, SealReveal(mode: mode, onComplete: () => done++), reduced: true);
      await run(tester, 50);
      expect((moving(tester), done), (false, 1));
    });
  }

  for (final reduced in [false, true]) {
    testWidgets('mist lands once and the badge settles, Reduce motion ${reduced ? 'on' : 'off'}', (tester) async {
      final from = GlobalKey(), to = GlobalKey();
      var landed = 0;
      await stage(
        tester,
        StatefulBuilder(
          builder: (context, set) => Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            TextButton(key: from, onPressed: () => MistFlight.launch(context, from: from, to: to, onArrive: () => set(() => landed++)), child: const Text('Spray')),
            BagBadge(count: 1 + landed, child: SizedBox.square(key: to, dimension: 40)),
          ]),
        ),
        reduced: reduced,
      );
      await tester.tap(find.text('Spray'));
      await run(tester, 100);
      expect(landed, reduced ? 1 : 0);
      await run(tester, 2400);
      expect((landed, moving(tester)), (1, false));
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('notes rise in order and rest, Reduce motion ${reduced ? 'on' : 'off'}', (tester) async {
      await stage(
        tester,
        const Column(mainAxisSize: MainAxisSize.min, children: [
          RiseIn(index: 0, child: SizedBox.square(key: Key('top'), dimension: 40)),
          RiseIn(index: 2, child: SizedBox.square(key: Key('base'), dimension: 40)),
        ]),
        reduced: reduced,
      );
      double y(String key) => tester.getTopLeft(find.byKey(Key(key))).dy;
      await run(tester, 40);
      final (top, base) = (y('top'), y('base'));
      await run(tester, 900);
      expect(moving(tester), isFalse);
      expect(y('top') < top, !reduced);
      expect(y('base') < base, !reduced);
    });

    testWidgets('heat shimmer ${reduced ? 'is still under Reduce motion' : 'loops'}', (tester) async {
      await stage(tester, const SizedBox(width: 200, height: 100, child: HeatShimmer(temperature: 35)), reduced: reduced);
      await run(tester, 4000);
      expect(moving(tester), !reduced);
    });

    testWidgets('verify sweep stops when the seal is found, Reduce motion ${reduced ? 'on' : 'off'}', (tester) async {
      Widget sweep({required bool found}) => VerifySweep(found: found, child: const SizedBox.square(dimension: 110));
      await stage(tester, sweep(found: false), reduced: reduced);
      await run(tester, 3000);
      expect(moving(tester), !reduced);
      await stage(tester, sweep(found: true), reduced: reduced);
      await run(tester, 1500);
      expect(moving(tester), isFalse);
    });

    testWidgets('bottle follows drag, flick and arrow keys, then rests on a face, Reduce motion ${reduced ? 'on' : 'off'}', (tester) async {
      final faces = <int>[];
      await stage(tester, BottleTurn(scent: scentById('eko'), height: 200, onFace: faces.add), reduced: reduced);
      await tester.drag(find.byType(BottleTurn), const Offset(-140, 0));
      await run(tester, 1500);
      expect((faces.isNotEmpty, moving(tester)), (true, false));
      final dragged = faces.length;
      await tester.fling(find.byType(BottleTurn), const Offset(-60, 0), 900);
      await run(tester, 1500);
      expect((faces.length > dragged, moving(tester)), (true, false));
      final flicked = faces.length;
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await run(tester, 1500);
      expect((faces.length > flicked, moving(tester)), (true, false));
    });
  }

  testWidgets('countdown ticks once a second and reports the end once', (tester) async {
    var expired = 0;
    await stage(
      tester,
      CountdownRing(deadline: DateTime.now().add(const Duration(seconds: 90)), window: const Duration(seconds: 90), onExpired: () => expired++),
      reduced: true,
    );
    expect(find.textContaining('01:'), findsOneWidget);
    expect(moving(tester), isFalse);
    await tester.pumpWidget(const SizedBox());
    await stage(
      tester,
      CountdownRing(deadline: DateTime.now().subtract(const Duration(seconds: 1)), window: const Duration(seconds: 90), onExpired: () => expired++),
      reduced: true,
    );
    await tester.pump(const Duration(seconds: 3));
    expect(expired, 1);
    expect(find.textContaining('00:00'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
