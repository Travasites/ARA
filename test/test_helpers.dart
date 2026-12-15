import 'package:ara_app/app/ara_app.dart';
import 'package:ara_app/state/app_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

bool _fontsLoaded = false;

/// Loads the real ÀRÀ fonts so text measures as it does in the app
/// (the default test font is much wider and would cause false overflows).
Future<void> loadAraFonts() async {
  if (_fontsLoaded) return;
  final families = {
    'BodoniModa': ['assets/fonts/BodoniModa-Variable.ttf', 'assets/fonts/BodoniModa-Italic-Variable.ttf'],
    'Manrope': ['assets/fonts/Manrope-Variable.ttf'],
  };
  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    for (final f in entry.value) {
      loader.addFont(rootBundle.load(f));
    }
    await loader.load();
  }
  _fontsLoaded = true;
}

/// Pumps [home] at the 390 × 844 phone size used on the design canvas.
Future<AppState> pumpScreen(WidgetTester tester, Widget home, {AppState? state, Duration settle = const Duration(seconds: 1)}) async {
  await loadAraFonts();
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final s = state ?? (AppState()..setFlag('app.reduceMotion', true));
  await tester.pumpWidget(AraApp(state: s, home: home));
  await tester.pump(settle);
  return s;
}
