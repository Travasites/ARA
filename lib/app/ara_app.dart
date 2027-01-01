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
            child: WideFrame(child: child ?? const SizedBox.shrink()),
          ),
        ),
      ),
    );
  }
}

/// The screens are drawn for a phone. On a tablet or a wide browser window they
/// sit in a centred column, so nothing stretches out of shape.
class WideFrame extends StatelessWidget {
  const WideFrame({super.key, required this.child});
  final Widget child;

  static const double maxWidth = 520;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final wide = media.size.width > maxWidth + 80;
    // The same widgets at every width, so resizing the window keeps your place.
    return ColoredBox(
      color: AraColors.sand,
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(border: wide ? const Border.symmetric(vertical: BorderSide(color: AraColors.line)) : null),
          child: SizedBox(
            width: wide ? maxWidth : media.size.width,
            child: ClipRect(
              child: MediaQuery(
                data: wide ? media.copyWith(size: Size(maxWidth, media.size.height)) : media,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
