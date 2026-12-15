import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../features/arrival.dart';
import '../state/app_state.dart';
import '../theme/ara_theme.dart';
import 'scroll_behavior.dart';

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
        scrollBehavior: const AraScrollBehavior(),
        home: home ?? const SplashScreen(),
        // Dark status bar text by default; indigo screens and panels switch it to light themselves.
        builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark,
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 2,
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}
