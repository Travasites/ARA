import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../data/catalog.dart';
import '../theme/ara_theme.dart';
import '../theme/motion.dart';
import '../ui/art/art.dart';

/// 06 · Bottle turn. The bottle is a four-faced prism: it follows the finger in
/// 3D and springs (300/22) to the nearest face on release. Reduce motion: the
/// face changes without the spring. Left/right arrow keys also turn it.
class BottleTurn extends StatefulWidget {
  const BottleTurn({super.key, required this.scent, this.height = 340, this.onFace});
  final Scent scent;
  final double height;
  final ValueChanged<int>? onFace;

  @override
  State<BottleTurn> createState() => BottleTurnState();
}

class BottleTurnState extends State<BottleTurn> with SingleTickerProviderStateMixin {
  static const _quarter = math.pi / 2;
  late final AnimationController _angle = AnimationController.unbounded(vsync: this, value: 0)..addListener(_reportFace);
  int _face = 0;

  double get _radiansPerPixel => 1 / (widget.height * 0.42);

  void _reportFace() {
    final f = ((_angle.value / _quarter).round() % 4 + 4) % 4;
    if (f != _face) {
      _face = f;
      widget.onFace?.call(f);
    }
  }

  void _settle(double velocity) {
    final projected = _angle.value + velocity * 0.15;
    final target = (projected / _quarter).round() * _quarter;
    if (AraMotion.reduced(context)) {
      _angle.value = target;
      return;
    }
    _angle.animateWith(SpringSimulation(AraMotion.settle, _angle.value, target, velocity));
  }

  /// Turns one face left (-1) or right (+1).
  void step(int dir) {
    final target = ((_angle.value / _quarter).round() + dir) * _quarter;
    HapticFeedback.selectionClick();
    if (AraMotion.reduced(context)) {
      _angle.value = target;
    } else {
      _angle.animateWith(SpringSimulation(AraMotion.settle, _angle.value, target, 0));
    }
  }

  @override
  void dispose() {
    _angle.dispose();
    super.dispose();
  }

  Widget _face3d(double theta, int index, Widget child, double offset) {
    final a = theta + index * _quarter;
    if (math.cos(a) <= 0.02) return const SizedBox.shrink();
    final m = Matrix4.identity()
      ..setEntry(3, 2, 0.0011)
      ..rotateY(a)
      ..multiply(Matrix4.translationValues(0, 0, -offset));
    final shade = (1 - math.cos(a)) * 0.22;
    return Transform(
      alignment: Alignment.center,
      transform: m,
      child: shade > 0.01
          ? ColorFiltered(
              colorFilter: ColorFilter.mode(AraColors.ink.withValues(alpha: shade), BlendMode.srcATop),
              child: child,
            )
          : child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.height;
    final w = h * AraBottle.aspect;
    final d = h * BottleSide.aspect;
    final front = RepaintBoundary(child: AraBottle(widget.scent, height: h, shadow: false));
    final back = RepaintBoundary(child: AraBottle(widget.scent, height: h, shadow: false, face: BottleFace.back));
    final side = RepaintBoundary(child: BottleSide(widget.scent, height: h));
    return Semantics(
      label: '${widget.scent.name} bottle, face ${_face + 1} of 4',
      hint: 'Swipe left or right to turn the bottle',
      onIncrease: () => step(1),
      onDecrease: () => step(-1),
      child: Focus(
        onKeyEvent: (node, event) {
          if (event is! KeyDownEvent) return KeyEventResult.ignored;
          if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
            step(-1);
            return KeyEventResult.handled;
          }
          if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
            step(1);
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          dragStartBehavior: DragStartBehavior.down,
          onHorizontalDragStart: (_) => _angle.stop(),
          onHorizontalDragUpdate: (u) => _angle.value -= u.delta.dx * _radiansPerPixel,
          onHorizontalDragEnd: (e) => _settle(-e.velocity.pixelsPerSecond.dx * _radiansPerPixel),
          child: SizedBox(
            width: math.max(w, d) * 1.25,
            height: h + 16,
            child: AnimatedBuilder(
              animation: _angle,
              builder: (context, _) {
                final t = _angle.value;
                return Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    Positioned(
                      bottom: 0,
                      child: Container(
                        width: w * 0.74,
                        height: 10,
                        decoration: BoxDecoration(
                          color: AraColors.ink.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                    _face3d(t, 0, front, d * 0.38),
                    _face3d(t, 1, side, w * 0.387),
                    _face3d(t, 2, back, d * 0.38),
                    _face3d(t, 3, side, w * 0.387),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
