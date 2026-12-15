import 'package:material_ui/material_ui.dart';

import '../features/arrival.dart';
import '../state/app_state.dart';
import '../theme/ara_theme.dart';

class AraApp extends StatelessWidget {
  const AraApp({super.key, required this.state, this.home});

  final AppState state;

  /// Override the first screen (used by tests and the design QA gallery).
  final Widget? home;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(
        title: 'ÀRÀ',
        debugShowCheckedModeBanner: false,
        theme: araTheme(),
        home: home ?? const SplashScreen(),
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.6,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}
