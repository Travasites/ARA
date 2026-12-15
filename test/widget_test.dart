import 'package:ara_app/app/ara_app.dart';
import 'package:ara_app/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('app boots to the splash and enters the welcome screen', (tester) async {
    await loadAraFonts();
    final state = AppState()..setFlag('app.reduceMotion', true);
    await tester.pumpWidget(AraApp(state: state));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('ÀRÀ'), findsWidgets);
    await tester.tap(find.text('ENTER THE MAISON'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Where should we\ndeliver your scent?'), findsOneWidget);
  });
}
