import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../data/catalog.dart';
import '../../theme/ara_theme.dart';

/// A scalloped circle: the wax-seal outline used by the logo, caps and icons.
Path scallopPath(Offset c, double r, {int bumps = 16, double amp = 0.045}) {
  final p = Path();
  final n = bumps * 8;
  for (var i = 0; i <= n; i++) {
    final t = 2 * math.pi * i / n;
    final rr = r * (1 + amp * math.cos(bumps * t));
    final pt = Offset(c.dx + rr * math.sin(t), c.dy - rr * math.cos(t));
    if (i == 0) {
      p.moveTo(pt.dx, pt.dy);
    } else {
      p.lineTo(pt.dx, pt.dy);
    }
  }
  return p..close();
}

TextPainter _letter(String text, TextStyle style) =>
    TextPainter(text: TextSpan(text: text, style: style), textDirection: TextDirection.ltr)..layout();

void _paintCentered(Canvas canvas, TextPainter tp, Offset baselineCenter) {
  final baseline = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
  tp.paint(canvas, Offset(baselineCenter.dx - tp.width / 2, baselineCenter.dy - baseline));
}

// ─────────────────────────────── Seal ───────────────────────────────

/// The ÀRÀ wax seal: scalloped disc, brass rings and the engraved À.
class SealMark extends StatelessWidget {
  const SealMark({
    super.key,
    this.size = 120,
    this.fill = AraColors.laterite,
    this.ring = AraColors.brassLight,
    this.letter = AraColors.ivory,
    this.semanticLabel = 'ÀRÀ seal',
  });

  final double size;
  final Color fill;
  final Color ring;
  final Color letter;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final art = SizedBox.square(dimension: size, child: CustomPaint(painter: _SealPainter(fill, ring, letter)));
    return semanticLabel == null ? ExcludeSemantics(child: art) : Semantics(label: semanticLabel, image: true, child: art);
  }
}

class _SealPainter extends CustomPainter {
  _SealPainter(this.fill, this.ring, this.letter);
  final Color fill, ring, letter;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 120;
    canvas.save();
    canvas.scale(s);
    const c = Offset(60, 60);
    canvas.drawPath(scallopPath(c, 54), Paint()..color = fill);
    canvas.drawCircle(c, 41, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = ring);
    final dotted = Paint()..color = ring;
    for (var i = 0; i < 48; i++) {
      final t = 2 * math.pi * i / 48;
      canvas.drawCircle(Offset(c.dx + 36 * math.sin(t), c.dy - 36 * math.cos(t)), 0.45, dotted);
    }
    final tp = _letter('À', AraType.serif(40, color: letter));
    _paintCentered(canvas, tp, const Offset(60, 74));
    tp.dispose();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SealPainter old) => old.fill != fill || old.ring != ring || old.letter != letter;
}

// ─────────────────────────────── Bottle ───────────────────────────────

/// The scent's bottle, as a product image. Every part of the app shows the bottle through this widget,
/// so swapping `assets/bottles` for studio photos later changes it everywhere.
class AraBottle extends StatelessWidget {
  const AraBottle(this.scent, {super.key, this.height = 220, this.shadow = true});

  final Scent scent;
  final double height;
  final bool shadow;

  static const aspect = 124 / 220;
  static String asset(String scentId) => 'assets/bottles/$scentId.webp';

  @override
  Widget build(BuildContext context) => Semantics(
        label: '${scent.name} bottle',
        image: true,
        child: SizedBox(
          width: height * aspect,
          height: height,
          child: Stack(fit: StackFit.expand, children: [
            if (shadow) BottleShadow(height: height),
            Image.asset(
              asset(scent.id),
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
              excludeFromSemantics: true,
              frameBuilder: (_, child, frame, sync) =>
                  sync ? child : AnimatedOpacity(opacity: frame == null ? 0 : 1, duration: const Duration(milliseconds: 220), child: child),
            ),
          ]),
        ),
      );
}

/// The soft contact shadow where a bottle stands.
class BottleShadow extends StatelessWidget {
  const BottleShadow({super.key, required this.height});
  final double height;

  @override
  Widget build(BuildContext context) => Align(
        alignment: const Alignment(0, 0.93),
        child: Container(
          width: height * AraBottle.aspect * 0.72,
          height: height * 0.016,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(height * 0.01),
            boxShadow: [BoxShadow(color: AraColors.ink.withValues(alpha: 0.38), blurRadius: height * 0.03, spreadRadius: height * 0.002)],
          ),
        ),
      );
}

// ─────────────────────────────── Adire pattern ───────────────────────────────

/// Resist-dye inspired line pattern for indigo panels: rings, a dot and corner ticks.
class AdirePattern extends StatelessWidget {
  const AdirePattern({super.key, this.color = AraColors.brassLight, this.opacity = 0.1, this.tile = 56});
  final Color color;
  final double opacity;
  final double tile;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: ExcludeSemantics(
          child: CustomPaint(painter: _AdirePainter(color.withValues(alpha: opacity), tile), size: Size.infinite),
        ),
      );
}

class _AdirePainter extends CustomPainter {
  _AdirePainter(this.color, this.tile);
  final Color color;
  final double tile;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = color;
    final fill = Paint()..color = color;
    final k = tile / 56;
    for (var y = 0.0; y < size.height; y += tile) {
      for (var x = 0.0; x < size.width; x += tile) {
        final c = Offset(x + tile / 2, y + tile / 2);
        canvas.drawCircle(c, 14 * k, line);
        canvas.drawCircle(c, 7 * k, line);
        canvas.drawCircle(c, 1.6 * k, fill);
        final t = 8 * k;
        canvas.drawLine(Offset(x, y), Offset(x + t, y + t), line);
        canvas.drawLine(Offset(x + tile, y), Offset(x + tile - t, y + t), line);
        canvas.drawLine(Offset(x, y + tile), Offset(x + t, y + tile - t), line);
        canvas.drawLine(Offset(x + tile, y + tile), Offset(x + tile - t, y + tile - t), line);
      }
    }
  }

  @override
  bool shouldRepaint(_AdirePainter old) => old.color != color || old.tile != tile;
}

// ─────────────────────────────── Tracking map ───────────────────────────────

/// Stylised map for order tracking: roads, lagoon, dashed route, rider and home pins.
/// [progress] (0–1) moves the rider along the route.
class TrackingMap extends StatelessWidget {
  const TrackingMap({super.key, this.progress = 0.55, this.height = 360});
  final double progress;
  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Map: rider on the way to your address',
        image: true,
        child: SizedBox(height: height, width: double.infinity, child: CustomPaint(painter: _MapPainter(progress))),
      );
}

class _MapPainter extends CustomPainter {
  _MapPainter(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    final s = size.width / 390;
    canvas.scale(s, size.height / 360);
    canvas.drawRect(const Rect.fromLTWH(0, 0, 390, 360), Paint()..color = const Color(0xFFE9E1D2));
    final lagoon = Path()
      ..moveTo(0, 250)
      ..cubicTo(70, 230, 120, 270, 190, 255)
      ..cubicTo(260, 240, 320, 210, 390, 228)
      ..lineTo(390, 360)
      ..lineTo(0, 360)
      ..close();
    canvas.drawPath(lagoon, Paint()..color = const Color(0xFFBFD3D0));
    final roads = [
      (const Offset(0, 60), const Offset(390, 110)),
      (const Offset(40, 0), const Offset(120, 360)),
      (const Offset(260, 0), const Offset(230, 250)),
      (const Offset(0, 170), const Offset(390, 190)),
      (const Offset(330, 0), const Offset(380, 230)),
    ];
    final road = Paint()..color = AraColors.paper..strokeWidth = 10..strokeCap = StrokeCap.butt;
    final edge = Paint()..color = const Color(0xFFD8CDBA)..strokeWidth = 1;
    for (final (a, b) in roads) {
      canvas.drawLine(a, b, road);
      canvas.drawLine(a, b, edge);
    }
    final route = Path()
      ..moveTo(70, 84)
      ..cubicTo(110, 120, 150, 150, 196, 176)
      ..cubicTo(242, 202, 250, 196, 296, 196);
    final dash = Paint()..style = PaintingStyle.stroke..strokeWidth = 4..strokeCap = StrokeCap.round..color = AraColors.brass;
    for (final metric in route.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 11) {
        canvas.drawPath(metric.extractPath(d, d + 2), dash);
      }
      final pos = metric.getTangentForOffset(metric.length * progress.clamp(0, 1))?.position ?? const Offset(190, 172);
      canvas.drawCircle(pos, 22, Paint()..color = AraColors.ink.withValues(alpha: 0.12));
      canvas.drawCircle(pos, 14, Paint()..color = AraColors.ink);
      canvas.drawCircle(pos, 4, Paint()..color = AraColors.brassLight);
    }
    final pin = Path()
      ..moveTo(296, 210)
      ..cubicTo(296, 210, 280, 196, 280, 184)
      ..cubicTo(280, 175, 287, 168, 296, 168)
      ..cubicTo(305, 168, 312, 175, 312, 184)
      ..cubicTo(312, 196, 296, 210, 296, 210)
      ..close();
    canvas.drawPath(pin, Paint()..color = AraColors.laterite);
    canvas.drawCircle(const Offset(296, 184), 6, Paint()..color = AraColors.paper);
    final label = _letter('LAGOON', AraType.sans(11, weight: FontWeight.w700, letterSpacing: 2, color: AraColors.lagoon));
    label.paint(canvas, const Offset(22, 288));
    label.dispose();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MapPainter old) => old.progress != progress;
}
