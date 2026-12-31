import 'package:ara_app/data/city.dart';
import 'package:ara_app/motion/press_scale.dart';
import 'package:ara_app/state/app_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_helpers.dart';

/// Presses every button on every screen: each must change something, and back must always lead back.
void main() {
  const base = Key('base');

  // Rightly does nothing here: nothing is chosen to clear, the demo bag is already full or not on show,
  // and there is no order to move along.
  const idle = {
    '07 Filters': {'Clear'},
    '35 Design QA': {'Fill bag', 'Empty bag', 'Advance order'},
  };

  /// Opens the screen on top of a plain page, as the app would, so Back has somewhere to go.
  Future<AppState> open(WidgetTester tester, Widget Function(AppState) build, {required bool atEnd, City city = City.lagos}) async {
    await tester.pumpWidget(const SizedBox());
    final state = testState(city: city);
    final page = build(state);
    await pumpScreen(tester, const Scaffold(key: base), state: state, phone: Phone.iPhone16Pro);
    tester.state<NavigatorState>(find.byType(Navigator).first).push(MaterialPageRoute<void>(builder: (_) => page)).ignore();
    await settle(tester);
    if (atEnd) await scrollToEnd(tester);
    return state;
  }

  List<SemanticsNode> nodes(WidgetTester tester) {
    final all = <SemanticsNode>[];
    void visit(SemanticsNode n) {
      all.add(n);
      n.visitChildren((c) {
        visit(c);
        return true;
      });
    }

    visit(tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
    return all;
  }

  /// Buttons a finger can reach now, as (name, position). Skips ones already chosen: pressing the
  /// current tab or size again rightly does nothing.
  List<(String, Offset)> buttons(WidgetTester tester) => [
        for (final e in find.byType(PressScale).hitTestable().evaluate())
          if (e.widget case PressScale(onTap: _?, :final selected, :final semanticLabel) when selected != true)
            (
              semanticLabel ?? tester.widgetList<RichText>(find.descendant(of: find.byWidget(e.widget), matching: find.byType(RichText))).map((r) => r.text.toPlainText()).join(' '),
              tester.getCenter(find.byWidget(e.widget)),
            ),
      ];

  String words(WidgetTester tester) => nodes(tester).map((n) => '${n.label}|${n.value}|${n.getSemanticsData().flagsCollection}|${n.rect}').join('\n');

  Future<Uint8List> picture(WidgetTester tester) async => (await tester.runAsync(() async {
        final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
        final image = await layer.toImage(Offset.zero & const Size(804, 1748), pixelRatio: 0.5);
        final bytes = await image.toByteData();
        image.dispose();
        return bytes!.buffer.asUint8List();
      }))!;

  for (final MapEntry(key: name, value: build) in allScreens.entries) {
    testWidgets('every button on $name does something', variant: TargetPlatformVariant.only(TargetPlatform.iOS), (tester) async {
      final semantics = tester.ensureSemantics();
      var calls = 0;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method.startsWith('Clipboard')) calls++;
        return null;
      });
      final dead = <String>{};
      final seen = <String>{};
      for (final atEnd in [false, true]) {
        await open(tester, build, atEnd: atEnd);
        final count = buttons(tester).length;
        for (var i = 0; i < count; i++) {
          if (i > 0) await open(tester, build, atEnd: atEnd);
          final list = buttons(tester);
          if (i >= list.length) break;
          final (label, at) = list[i];
          if (!seen.add('$label ${atEnd ? '' : at}')) continue;
          final before = words(tester);
          final pixels = await picture(tester);
          calls = 0;
          await tester.tapAt(at);
          await settle(tester, frames: 8);
          if (calls == 0 && before == words(tester) && listEquals(pixels, await picture(tester))) dead.add(label);
          await settle(tester, frames: 30); // let toasts and timers finish
        }
      }
      if (name != '32 Loading') expect(seen, isNotEmpty);
      expect(dead.difference(idle[name] ?? {}), isEmpty);
      semantics.dispose();
    });

    testWidgets('back leaves $name', variant: TargetPlatformVariant.only(TargetPlatform.android), (tester) async {
      await open(tester, build, atEnd: false);
      expect(find.byKey(base), findsNothing);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byKey(base), findsOneWidget);
    });

    // The city picker lists every city, a review keeps its writer's city, and the demo order here is a Lagos one.
    if (const {'02 Welcome & city', '11 Reviews', '25 Order confirmed'}.contains(name)) continue;
    for (final city in [City.accra, City.nairobi]) {
      testWidgets('$name speaks for ${city.name}', (tester) async {
        final odd = <String>{};
        for (final atEnd in [false, true]) {
          await open(tester, build, atEnd: atEnd, city: city);
          for (final t in tester.widgetList<RichText>(find.byType(RichText))) {
            final s = t.text.toPlainText();
            if (RegExp('₦|Naira|Lekki|Ikoyi|Nigeria|USSD|Verve|\\+234').hasMatch(s)) odd.add(s);
          }
        }
        expect(odd, isEmpty);
      });
    }
  }
}
