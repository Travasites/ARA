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

enum BottleFace { front, back }

/// The ÀRÀ bottle: a squared glass block with a brass collar and a wax-seal cap.
/// Drawn on a 124 × 220 grid and scaled to [height].
class AraBottle extends StatelessWidget {
  const AraBottle(this.scent, {super.key, this.height = 220, this.label = true, this.shadow = true, this.face = BottleFace.front});

  final Scent scent;
  final double height;
  final bool label;
  final bool shadow;
  final BottleFace face;

  static const aspect = 124 / 220;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '${scent.name} bottle',
        image: true,
        child: SizedBox(
          width: height * aspect,
          height: height,
          child: CustomPaint(painter: _BottlePainter(scent, label && face == BottleFace.front, shadow, face)),
        ),
      );
}

class _BottlePainter extends CustomPainter {
  _BottlePainter(this.scent, this.label, this.shadow, this.face);
  final Scent scent;
  final bool label, shadow;
  final BottleFace face;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.height / 220);
    if (shadow) {
      canvas.drawOval(Rect.fromCenter(center: const Offset(62, 214), width: 92, height: 10),
          Paint()..color = AraColors.ink.withValues(alpha: 0.14));
    }
    final glass = RRect.fromRectAndRadius(const Rect.fromLTWH(14, 62, 96, 146), const Radius.circular(12));
    canvas.drawRRect(glass, Paint()..color = const Color(0x8CFFFFFF));
    canvas.drawRRect(glass, Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = AraColors.ink.withValues(alpha: 0.18));
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(20, 80, 84, 122), const Radius.circular(8)),
        Paint()..color = scent.liquid.withValues(alpha: 0.88));
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(20, 80, 84, 10), const Radius.circular(4)),
        Paint()..color = const Color(0x2EFFFFFF));
    final hx = face == BottleFace.front ? 24.0 : 100.0;
    canvas.drawLine(Offset(hx, 92), Offset(hx, 192),
        Paint()..color = const Color(0x73FFFFFF)..strokeWidth = 3..strokeCap = StrokeCap.round);
    if (label) {
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(34, 118, 56, 44), const Radius.circular(2)),
          Paint()..color = AraColors.paper.withValues(alpha: 0.94));
      final mark = _letter('ÀRÀ', AraType.serif(11, color: AraColors.ink, letterSpacing: 2.4));
      _paintCentered(canvas, mark, const Offset(63.2, 136));
      mark.dispose();
      canvas.drawLine(const Offset(48, 142), const Offset(76, 142), Paint()..color = AraColors.brass..strokeWidth = 0.6);
      final name = _letter(scent.name.toUpperCase(), AraType.sans(5.2, weight: FontWeight.w700, letterSpacing: 1, color: AraColors.ink));
      _paintCentered(canvas, name, const Offset(62.5, 153));
      name.dispose();
    }
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(46, 44, 32, 20), const Radius.circular(3)), Paint()..color = AraColors.brass);
    canvas.drawRect(const Rect.fromLTWH(46, 50, 32, 2), Paint()..color = AraColors.brassDeep);
    canvas.drawPath(scallopPath(const Offset(62, 26), 23, bumps: 14, amp: 0.05), Paint()..color = AraColors.laterite);
    canvas.drawCircle(const Offset(62, 26), 15.5, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = AraColors.brassLight);
    final a = _letter('À', AraType.serif(17, color: AraColors.ivory));
    _paintCentered(canvas, a, const Offset(62, 32.5));
    a.dispose();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BottlePainter old) =>
      old.scent.id != scent.id || old.label != label || old.shadow != shadow || old.face != face;
}

/// Side view of the bottle for the 3D turn: depth is 55% of the width.
class BottleSide extends StatelessWidget {
  const BottleSide(this.scent, {super.key, this.height = 220});
  final Scent scent;
  final double height;
  static const aspect = 68 / 220;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: height * aspect,
        height: height,
        child: CustomPaint(painter: _SidePainter(scent.liquid)),
      );
}

class _SidePainter extends CustomPainter {
  _SidePainter(this.liquid);
  final Color liquid;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.height / 220);
    final glass = RRect.fromRectAndRadius(const Rect.fromLTWH(8, 62, 52, 146), const Radius.circular(10));
    canvas.drawRRect(glass, Paint()..color = const Color(0x8CFFFFFF));
    canvas.drawRRect(glass, Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = AraColors.ink.withValues(alpha: 0.18));
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(12, 80, 44, 122), const Radius.circular(7)),
        Paint()..color = Color.lerp(liquid, AraColors.ink, 0.12)!.withValues(alpha: 0.9));
    canvas.drawLine(const Offset(16, 92), const Offset(16, 192),
        Paint()..color = const Color(0x59FFFFFF)..strokeWidth = 2.5..strokeCap = StrokeCap.round);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(22, 44, 24, 20), const Radius.circular(3)), Paint()..color = AraColors.brassDeep);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(30, 3, 8, 46), const Radius.circular(4)), Paint()..color = AraColors.laterite);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SidePainter old) => old.liquid != liquid;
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
