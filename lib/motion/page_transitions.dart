import 'package:flutter/widgets.dart';

import '../theme/motion.dart';

/// ÀRÀ page transition: fade with a short rise on the emphasized curve.
/// Used everywhere except iPhone and Mac, which get the system slide with swipe-back.
class AraPageTransitionsBuilder extends PageTransitionsBuilder {
  const AraPageTransitionsBuilder();

  @override
  Duration get transitionDuration => AraMotion.slow;

  @override
  Duration get reverseTransitionDuration => AraMotion.base;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      _FadeAndRise(animation: animation, child: child);
}

class _FadeAndRise extends StatefulWidget {
  const _FadeAndRise({required this.animation, required this.child});
  final Animation<double> animation;
  final Widget child;

  @override
  State<_FadeAndRise> createState() => _FadeAndRiseState();
}

class _FadeAndRiseState extends State<_FadeAndRise> {
  late CurvedAnimation _fade;
  late CurvedAnimation _rise;

  void _bind() {
    _fade = CurvedAnimation(parent: widget.animation, curve: const Interval(0, 0.6), reverseCurve: AraMotion.exit);
    _rise = CurvedAnimation(parent: widget.animation, curve: AraMotion.emphasized, reverseCurve: AraMotion.exit);
  }

  void _unbind() {
    _fade.dispose();
    _rise.dispose();
  }

  @override
  void initState() {
    super.initState();
    _bind();
  }

  @override
  void didUpdateWidget(_FadeAndRise old) {
    super.didUpdateWidget(old);
    if (old.animation == widget.animation) return;
    _unbind();
    _bind();
  }

  @override
  void dispose() {
    _unbind();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: _fade,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.035), end: Offset.zero).animate(_rise),
          child: widget.child,
        ),
      );
}
