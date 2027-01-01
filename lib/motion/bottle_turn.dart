import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../data/catalog.dart';
import '../theme/motion.dart';
import '../ui/art/art.dart';

/// 06 · Bottle turn. The bottle follows the finger through rendered views of a full turn,
/// and springs (300/22) to the nearest of its four faces on release. Reduce motion: the
/// face changes without the spring. Left/right arrow keys also turn it.
class BottleTurn extends StatefulWidget {
  const BottleTurn({super.key, required this.scent, this.height = 340, this.onFace, this.onReady});
  final Scent scent;
  final double height;
  final ValueChanged<int>? onFace;

  /// Called once the turning views have loaded, so the screen can say that the bottle turns.
  final VoidCallback? onReady;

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
    _stream?.removeListener(_onSheet);
    _sheet?.dispose();
    _angle.dispose();
    super.dispose();
  }

  ui.Image? _sheet;
  ImageStream? _stream;
  late final ImageStreamListener _onSheet = ImageStreamListener((info, _) {
    if (!mounted) return info.dispose();
    setState(() {
      _sheet?.dispose();
      _sheet = info.image;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onReady?.call();
    });
  }, onError: (_, _) {}); // without the views, the bottle still shows its front

  void _loadSheet() {
    _stream?.removeListener(_onSheet);
    _stream = AssetImage('assets/bottles/${widget.scent.id}_turn.webp').resolve(createLocalImageConfiguration(context))..addListener(_onSheet);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadSheet();
  }

  @override
  void didUpdateWidget(BottleTurn old) {
    super.didUpdateWidget(old);
    if (old.scent.id != widget.scent.id) _loadSheet();
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.height;
    final w = h * AraBottle.aspect;
    final front = RepaintBoundary(child: AraBottle(widget.scent, height: h));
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
            width: w * 1.25,
            height: h,
            child: Center(
              child: AnimatedBuilder(
                animation: _angle,
                builder: (context, _) {
                  final sheet = _sheet;
                  if (sheet == null) return front;
                  final count = BottleViewPainter.countIn(sheet);
                  final view = (-_angle.value / (2 * math.pi) * count).round() % count;
                  if (view == 0) return front;
                  return SizedBox(
                    width: w,
                    height: h,
                    child: Stack(fit: StackFit.expand, children: [
                      BottleShadow(height: h),
                      CustomPaint(painter: BottleViewPainter(sheet, view)),
                    ]),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One view from a sheet of evenly spaced turns, six across.
class BottleViewPainter extends CustomPainter {
  const BottleViewPainter(this.sheet, this.view);
  final ui.Image sheet;
  final int view;

  static const _across = 6;
  static int _rows(ui.Image sheet) => (sheet.height / (sheet.width / _across / AraBottle.aspect)).round();
  static int countIn(ui.Image sheet) => _rows(sheet) * _across;

  @override
  void paint(Canvas canvas, Size size) {
    final w = sheet.width / _across, h = sheet.height / _rows(sheet);
    canvas.drawImageRect(
      sheet,
      Rect.fromLTWH(view % _across * w, view ~/ _across * h, w, h),
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  @override
  bool shouldRepaint(BottleViewPainter old) => old.view != view || old.sheet != sheet;
}
