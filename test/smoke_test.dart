import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

/// Every Design QA screen on every phone, and at the largest text size, with no overflow or exception.
void main() {
  const matrix = [
    (Phone.iPhoneSe, 1.0),
    (Phone.iPhone16Pro, 1.3),
    (Phone.iPhone16ProMax, 1.0),
    (Phone.android, 1.3),
    (Phone.iPhoneSe, 2.0),
  ];

  for (final (phone, scale) in matrix) {
    group('${phone.label} at $scale×', () {
      for (final MapEntry(key: name, value: build) in allScreens.entries) {
        testWidgets(name, variant: TargetPlatformVariant.only(phone.platform), (tester) async {
          final state = testState();
          await pumpScreen(tester, build(state), phone: phone, textScale: scale, state: state);
          expect(tester.takeException(), isNull);
          await scrollToEnd(tester);
          expect(tester.takeException(), isNull, reason: 'while scrolling to the end');
        });
      }
    });
  }
}
