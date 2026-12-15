import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/ara_theme.dart';
import '../theme/motion.dart';

/// The app's page route. The animation comes from the theme: the system slide with swipe-back on
/// iPhone and Mac, the ÀRÀ fade-and-rise elsewhere (see `araTheme` and `AraPageTransitionsBuilder`).
/// Reduce motion: pages change at once, and swipe-back still works.
class AraRoute<T> extends MaterialPageRoute<T> {
  AraRoute({required super.builder, super.settings, super.fullscreenDialog});

  bool get _reduced => AraMotion.reduced(navigator!.context);

  @override
  Duration get transitionDuration => _reduced ? Duration.zero : super.transitionDuration;

  @override
  Duration get reverseTransitionDuration => _reduced ? Duration.zero : super.reverseTransitionDuration;
}

/// ÀRÀ bottom sheet: paper surface, 28 px top radius, drag handle.
/// Moves above the keyboard, and keeps its content clear of the home indicator.
Future<T?> showAraSheet<T>(BuildContext context, WidgetBuilder builder, {double heightFactor = 0.92}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AraColors.paper,
    barrierColor: AraColors.ink.withValues(alpha: 0.45),
    shape: const RoundedRectangleBorder(borderRadius: AraRadii.sheet),
    builder: (context) {
      final keyboard = MediaQuery.viewInsetsOf(context).bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: MediaQuery.removeViewInsets(
          context: context,
          removeBottom: true,
          child: LayoutBuilder(
            builder: (context, c) => SizedBox(
              height: math.min((c.maxHeight + keyboard) * heightFactor, c.maxHeight),
              child: SafeArea(
                top: false,
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(color: AraColors.line, borderRadius: BorderRadius.circular(2)),
                    ),
                    Expanded(child: builder(context)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
