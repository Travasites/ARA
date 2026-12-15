import 'package:ara_app/app/ara_app.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('app boots to the splash and enters the welcome screen', (tester) async {
    await tester.pumpWidget(AraApp(state: testState()));
    await settle(tester);
    expect(find.text('ÀRÀ'), findsWidgets);
    await tester.tap(find.text('ENTER THE MAISON'));
    await settle(tester);
    expect(find.text('Where should we\ndeliver your scent?'), findsOneWidget);
  });
}
