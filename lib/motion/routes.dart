import 'package:material_ui/material_ui.dart';

import '../theme/ara_theme.dart';
import '../theme/motion.dart';

/// Page transition: fade with a short rise on the emphasized curve.
/// Reduce motion: a plain fade.
class AraRoute<T> extends PageRouteBuilder<T> {
  AraRoute({required WidgetBuilder builder, super.settings, super.fullscreenDialog})
      : super(
          transitionDuration: AraMotion.slow,
          reverseTransitionDuration: AraMotion.base,
          pageBuilder: (context, animation, secondary) => builder(context),
          transitionsBuilder: (context, animation, secondary, child) {
            final fade = CurvedAnimation(parent: animation, curve: const Interval(0, 0.6), reverseCurve: AraMotion.exit);
            if (AraMotion.reduced(context)) return FadeTransition(opacity: fade, child: child);
            final rise = CurvedAnimation(parent: animation, curve: AraMotion.emphasized, reverseCurve: AraMotion.exit);
            return FadeTransition(
              opacity: fade,
              child: SlideTransition(
                position: Tween<Offset>(begin: const Offset(0, 0.035), end: Offset.zero).animate(rise),
                child: child,
              ),
            );
          },
        );
}

/// ÀRÀ bottom sheet: paper surface, 28 px top radius, drag handle.
Future<T?> showAraSheet<T>(BuildContext context, WidgetBuilder builder, {double heightFactor = 0.92}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AraColors.paper,
    barrierColor: AraColors.ink.withValues(alpha: 0.45),
    shape: const RoundedRectangleBorder(borderRadius: AraRadii.sheet),
    builder: (context) => FractionallySizedBox(
      heightFactor: heightFactor,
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
  );
}
