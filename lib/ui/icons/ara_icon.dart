import 'package:flutter/widgets.dart';

import '../../theme/ara_theme.dart';

part 'ara_glyphs.g.dart';

/// Vector data for one glyph on a 24 × 24 grid.
class AraGlyphData {
  const AraGlyphData({this.stroke, this.dots, this.accent});

  /// Line work, drawn with the icon colour.
  final Path? stroke;

  /// Small filled dots in the icon colour.
  final Path? dots;

  /// The brass seal-dot lozenge every ÀRÀ glyph carries.
  final Path? accent;
}

final Map<AraGlyph, AraGlyphData> _glyphCache = <AraGlyph, AraGlyphData>{};

AraGlyphData glyphData(AraGlyph g) => _glyphCache.putIfAbsent(g, () => _buildGlyph(g));

/// Sets the seal-dot colour for icons below it (the tab bar turns it lagoon when active).
class AraIconAccent extends InheritedWidget {
  const AraIconAccent({super.key, required this.color, required super.child});
  final Color color;

  static Color of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AraIconAccent>()?.color ?? AraColors.brass;

  @override
  bool updateShouldNotify(AraIconAccent oldWidget) => oldWidget.color != color;
}

/// An icon from the ÀRÀ Seal set: 1.5 px rounded line plus one brass lozenge.
class AraIcon extends StatelessWidget {
  const AraIcon(
    this.glyph, {
    super.key,
    this.size = 24,
    this.color,
    this.accent,
    this.strokeWidth = 1.5,
    this.semanticLabel,
  });

  final AraGlyph glyph;
  final double size;
  final Color? color;
  final Color? accent;
  final double strokeWidth;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = color ?? IconTheme.of(context).color ?? AraColors.ink;
    final a = accent ?? AraIconAccent.of(context);
    final paint = SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _GlyphPainter(glyphData(glyph), c, a, strokeWidth)),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: paint);
    return Semantics(label: semanticLabel, image: true, child: paint);
  }
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter(this.data, this.color, this.accent, this.strokeWidth);

  final AraGlyphData data;
  final Color color;
  final Color accent;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    final stroke = data.stroke;
    if (stroke != null) {
      canvas.drawPath(
        stroke,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = color,
      );
    }
    final dots = data.dots;
    if (dots != null) canvas.drawPath(dots, Paint()..color = color);
    final acc = data.accent;
    if (acc != null) canvas.drawPath(acc, Paint()..color = accent);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.data != data || old.color != color || old.accent != accent || old.strokeWidth != strokeWidth;
}
