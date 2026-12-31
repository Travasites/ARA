// Not part of `flutter test`. To write screenshots/<phone>/<screen>.png:
//   flutter test test_screenshots --update-goldens
import 'package:ara_app/app/ara_app.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/test_helpers.dart';

void main() {
  const matrix = [
    (Phone.iPhoneSe, 1.0, 'iphone_se'),
    (Phone.iPhone16Pro, 1.0, 'iphone_16_pro'),
    (Phone.iPhone16ProMax, 1.0, 'iphone_16_pro_max'),
    (Phone.android, 1.0, 'android'),
    (Phone.iPhoneSe, 2.0, 'iphone_se_text_200'),
  ];

  for (final (phone, scale, folder) in matrix) {
    for (final MapEntry(key: name, value: build) in allScreens.entries) {
      final file = name.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '_');
      testWidgets('$folder $name', variant: TargetPlatformVariant.only(phone.platform), (tester) async {
        debugDisableShadows = false; // draw real shadows, not the solid blocks tests use
        final state = testState();
        await pumpScreen(tester, build(state), phone: phone, textScale: scale, state: state);
        // Phones with a home indicator get a drawn Dynamic Island and indicator, to show anything hidden behind them.
        final overlay = OverlayEntry(
          builder: (_) => IgnorePointer(
            child: Stack(children: [
              if (phone.top > 50)
                Positioned(top: 14, left: 0, right: 0, child: Center(child: _pill(125, 37))),
              if (phone.bottom > 0) Positioned(bottom: 8, left: 0, right: 0, child: Center(child: _pill(139, 5))),
            ]),
          ),
        );
        tester.state<NavigatorState>(find.byType(Navigator).first).overlay!.insert(overlay);
        await tester.pump();
        await expectLater(find.byType(AraApp), matchesGoldenFile('../screenshots/$folder/$file.png'));
        overlay
          ..remove()
          ..dispose();
        await tester.pump();
        debugDisableShadows = true;
      });
    }
  }
}

Widget _pill(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: defaultTargetPlatform == TargetPlatform.iOS ? const Color(0xFF000000) : const Color(0x88888888), borderRadius: BorderRadius.circular(height / 2)),
    );
