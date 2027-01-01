import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/catalog.dart';
import '../../data/city.dart';
import '../../motion/press_scale.dart';
import '../../state/app_state.dart';
import '../../theme/ara_theme.dart';
import '../art/art.dart';
import '../icons/ara_icon.dart';

/// Smallest comfortable touch target, in logical pixels.
const double kTapTarget = 44;

/// Space to add at the end of a full-screen list so its last item stops above the home indicator.
double homeInset(BuildContext context) => MediaQuery.paddingOf(context).bottom;

/// Copies [text] and says so in [note].
Future<void> copyText(BuildContext context, String text, String note) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (context.mounted) showNote(context, note);
}

/// The public address of the app, used by the share buttons.
const araLink = 'https://ara-ten-indol.vercel.app';

/// Shows a short toast, replacing any toast already up.
void showNote(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text)));

/// How much bigger text is than the design size: 1.0 at the default setting, up to 2.0.
double textGrowth(BuildContext context) => MediaQuery.textScalerOf(context).scale(14) / 14;

// ─────────────────────────────── Text ───────────────────────────────

class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.color = AraColors.stone});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Text(text.toUpperCase(), style: AraType.eyebrow(color: color));
}

class SerifTitle extends StatelessWidget {
  const SerifTitle(this.text, {super.key, this.size = 30, this.color = AraColors.ink, this.italic = false, this.height = 1.15, this.align});
  final String text;
  final double size;
  final Color color;
  final bool italic;
  final double height;
  final TextAlign? align;

  @override
  Widget build(BuildContext context) => Semantics(
        header: true,
        child: Text(text, textAlign: align, style: AraType.serif(size, color: color, italic: italic, height: height)),
      );
}

class BodyText extends StatelessWidget {
  const BodyText(this.text, {super.key, this.size = 14.5, this.color = AraColors.stone, this.height = 1.5, this.align, this.weight = FontWeight.w500});
  final String text;
  final double size;
  final Color color;
  final double height;
  final TextAlign? align;
  final FontWeight weight;

  @override
  Widget build(BuildContext context) =>
      Text(text, textAlign: align, style: AraType.sans(size, color: color, height: height, weight: weight));
}

// ─────────────────────────────── Buttons ───────────────────────────────

enum AraButtonKind { primary, ink, outline, subtle, light, onDark, quiet }

class AraButton extends StatelessWidget {
  const AraButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.kind = AraButtonKind.ink,
    this.glyph,
    this.upper = true,
    this.height = 52,
    this.expand = true,
    this.fontSize,
    this.padding = 16,
  });

  final String label;
  final VoidCallback? onPressed;
  final AraButtonKind kind;
  final AraGlyph? glyph;
  final bool upper;
  final double height;
  final bool expand;
  final double? fontSize;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, Color? border) = switch (kind) {
      AraButtonKind.primary => (AraColors.laterite, Colors.white, null),
      AraButtonKind.ink => (AraColors.ink, AraColors.ivory, null),
      AraButtonKind.outline => (Colors.transparent, AraColors.ink, AraColors.ink),
      AraButtonKind.subtle => (Colors.transparent, AraColors.ink, AraColors.line),
      AraButtonKind.light => (AraColors.ivory, AraColors.ink, null),
      AraButtonKind.onDark => (Colors.transparent, AraColors.ivory, AraColors.brassLight.withValues(alpha: 0.6)),
      AraButtonKind.quiet => (Colors.transparent, AraColors.ink, null),
    };
    final disabled = onPressed == null;
    final style = upper
        ? AraType.button(color: fg).copyWith(fontSize: fontSize)
        : AraType.sans(fontSize ?? 14.5, weight: FontWeight.w600, color: fg);
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (glyph != null) ...[AraIcon(glyph!, size: 19, color: fg), const SizedBox(width: 10)],
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(upper ? label.toUpperCase() : label, style: style, maxLines: 1),
          ),
        ),
      ],
    );
    return Opacity(
      opacity: disabled ? 0.45 : 1,
      child: PressScale(
        onTap: onPressed,
        semanticLabel: label,
        child: Padding(
          // Short buttons keep their look; the touch area around them is still 44 px.
          padding: EdgeInsets.symmetric(vertical: math.max(0, (kTapTarget - height) / 2)),
          child: Container(
            height: height,
            padding: EdgeInsets.symmetric(horizontal: padding),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(999),
              border: border == null ? null : Border.all(color: border),
            ),
            child: ExcludeSemantics(child: content),
          ),
        ),
      ),
    );
  }
}

/// Round 44 px icon button with a label for screen readers.
class IconTap extends StatelessWidget {
  const IconTap(this.glyph, {super.key, required this.label, required this.onTap, this.color, this.background, this.size = 22});
  final AraGlyph glyph;
  final String label;
  final VoidCallback? onTap;
  final Color? color;
  final Color? background;
  final double size;

  @override
  Widget build(BuildContext context) => PressScale(
        onTap: onTap,
        semanticLabel: label,
        scale: 0.9,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: background, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: AraIcon(glyph, size: size, color: color),
        ),
      );
}

class AraTopBar extends StatelessWidget {
  const AraTopBar({super.key, this.title = '', this.onBack, this.trailing = const [], this.serif = false, this.backGlyph = AraGlyph.back, this.color});
  final String title;
  final VoidCallback? onBack;
  final List<Widget> trailing;
  final bool serif;
  final AraGlyph backGlyph;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final fg = color ?? AraColors.ink;
    final canPop = Navigator.of(context).canPop();
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          const SizedBox(width: 8),
          if (onBack != null || canPop)
            IconTap(backGlyph,
                label: backGlyph == AraGlyph.close ? 'Close' : 'Back',
                color: fg,
                onTap: onBack ?? () => Navigator.of(context).maybePop())
          else
            const SizedBox(width: 44),
          Expanded(
            child: Semantics(
              header: true,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  title,
                  maxLines: 1,
                  style: serif ? AraType.serif(19, color: fg) : AraType.sans(15, weight: FontWeight.w700, letterSpacing: 0.3, color: fg),
                ),
              ),
            ),
          ),
          if (trailing.isEmpty) const SizedBox(width: 44) else ...trailing,
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}

// ─────────────────────────────── Surfaces ───────────────────────────────

enum StripTone { lagoon, heat, paper, ink, laterite }

class InfoStrip extends StatelessWidget {
  const InfoStrip({super.key, required this.glyph, required this.child, this.tone = StripTone.paper, this.onTap, this.trailing});
  final AraGlyph glyph;
  final Widget child;
  final StripTone tone;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, Color? border) = switch (tone) {
      StripTone.lagoon => (AraColors.lagoonTint, AraColors.lagoonDeep, null),
      StripTone.heat => (AraColors.heatTint, AraColors.heatDeep, null),
      StripTone.paper => (AraColors.paper, AraColors.ink, AraColors.line),
      StripTone.ink => (AraColors.ink, AraColors.ivory, null),
      StripTone.laterite => (AraColors.lateriteTint, AraColors.laterite, null),
    };
    final box = Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(color: bg, borderRadius: AraRadii.tile, border: border == null ? null : Border.all(color: border)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AraIcon(glyph, size: 24, color: tone == StripTone.lagoon ? AraColors.lagoon : fg),
          const SizedBox(width: 12),
          Expanded(child: DefaultTextStyle.merge(style: AraType.sans(13, color: fg, height: 1.45), child: child)),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
    return onTap == null ? box : PressScale(onTap: onTap, focusRadius: AraRadii.tile, scale: 0.98, child: box);
  }
}

class PaperCard extends StatelessWidget {
  const PaperCard({super.key, required this.child, this.padding = const EdgeInsets.all(18), this.onTap, this.color = AraColors.paper, this.radius = AraRadii.card, this.selected = false, this.semanticLabel});
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color color;
  final BorderRadius radius;
  final bool selected;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final box = AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: radius,
        border: Border.all(color: selected ? AraColors.ink : AraColors.line, width: selected ? 2 : 1),
      ),
      child: child,
    );
    if (onTap == null) return box;
    return PressScale(onTap: onTap, focusRadius: radius, scale: 0.985, selected: selected, semanticLabel: semanticLabel, child: box);
  }
}

class StickyBar extends StatelessWidget {
  const StickyBar({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(color: AraColors.paper, border: Border(top: BorderSide(color: AraColors.line))),
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: 14),
          child: Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 4), child: child),
        ),
      );
}

/// Bottom area with plain buttons (no bar), for checkout and flows.
class BottomActions extends StatelessWidget {
  const BottomActions({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          child: Column(mainAxisSize: MainAxisSize.min, children: _gap(children, 10)),
        ),
      );
}

List<Widget> _gap(List<Widget> items, double g) => [
      for (var i = 0; i < items.length; i++) ...[if (i > 0) SizedBox(height: g), items[i]],
    ];

// ─────────────────────────────── Rows & choices ───────────────────────────────

class LineRow extends StatelessWidget {
  const LineRow(this.label, this.value, {super.key, this.strong = false, this.valueColor});
  final String label;
  final String value;
  final bool strong;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final style = AraType.sans(strong ? 16 : 14, weight: strong ? FontWeight.w700 : FontWeight.w500, color: valueColor ?? AraColors.ink);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style.copyWith(color: valueColor ?? AraColors.ink))),
          Text(value, style: style),
        ],
      ),
    );
  }
}

/// A selectable tile for radios and multi-select lists.
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.title,
    this.subtitle,
    required this.selected,
    required this.onTap,
    this.leading,
    this.trailing,
    this.showTick = true,
    this.minHeight = 66,
  });
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;
  final Widget? leading;
  final Widget? trailing;
  final bool showTick;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return PaperCard(
      selected: selected,
      onTap: onTap,
      radius: AraRadii.tile,
      semanticLabel: subtitle == null ? title : '$title. $subtitle',
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight - 26),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(title, style: AraType.sans(15, weight: FontWeight.w700)),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(subtitle!, style: AraType.sans(12.5, color: AraColors.stone, height: 1.4)),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 8), trailing!],
            if (showTick) ...[const SizedBox(width: 10), TickDot(on: selected)],
          ],
        ),
      ),
    );
  }
}

class TickDot extends StatelessWidget {
  const TickDot({super.key, required this.on, this.size = 26});
  final bool on;
  final double size;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: on ? AraColors.ink : Colors.transparent,
          border: on ? null : Border.all(color: AraColors.line, width: 1.5),
        ),
        alignment: Alignment.center,
        child: on ? AraIcon(AraGlyph.check, size: size * 0.55, color: AraColors.ivory, strokeWidth: 2.2) : null,
      );
}

class AraSwitch extends StatelessWidget {
  const AraSwitch({super.key, required this.value, required this.onChanged, this.label});
  final bool value;
  final ValueChanged<bool> onChanged;
  final String? label;

  @override
  Widget build(BuildContext context) => Semantics(
        toggled: value,
        label: label,
        child: PressScale(
          onTap: () => onChanged(!value),
          isButton: false,
          scale: 0.94,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: (kTapTarget - 30) / 2),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              width: 50,
              height: 30,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: value ? AraColors.ink : AraColors.line,
                borderRadius: BorderRadius.circular(15),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(color: value ? AraColors.brassLight : AraColors.paper, shape: BoxShape.circle),
                ),
              ),
            ),
          ),
        ),
      );
}

class ToggleRow extends StatelessWidget {
  const ToggleRow({super.key, required this.title, this.subtitle, required this.value, required this.onChanged, this.glyph});
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final AraGlyph? glyph;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AraColors.line))),
          child: Row(
            children: [
              if (glyph != null) ...[AraIcon(glyph!, size: 22), const SizedBox(width: 12)],
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AraType.sans(14.5, weight: FontWeight.w700)),
                      if (subtitle != null) Text(subtitle!, style: AraType.sans(12.5, color: AraColors.stone, height: 1.4)),
                    ],
                  ),
                ),
              ),
              AraSwitch(value: value, onChanged: onChanged, label: title),
            ],
          ),
        ),
      );
}

class LinkRow extends StatelessWidget {
  const LinkRow({super.key, required this.glyph, required this.title, this.subtitle, required this.onTap, this.color = AraColors.ink});
  final AraGlyph glyph;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => PressScale(
        onTap: onTap,
        scale: 0.99,
        focusRadius: AraRadii.small,
        semanticLabel: subtitle == null ? title : '$title. $subtitle',
        child: Container(
          constraints: const BoxConstraints(minHeight: 62),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AraColors.line))),
          child: ExcludeSemantics(
            child: Row(
              children: [
                AraIcon(glyph, size: 22, color: color),
                const SizedBox(width: 14),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: AraType.sans(14.5, weight: FontWeight.w700, color: color)),
                        if (subtitle != null) Text(subtitle!, style: AraType.sans(12.5, color: AraColors.stone, height: 1.4)),
                      ],
                    ),
                  ),
                ),
                const AraIcon(AraGlyph.chevron, size: 18, color: AraColors.stone),
              ],
            ),
          ),
        ),
      );
}

/// A tappable list row with a bottom rule (search results, order lines).
class PressScaleRow extends StatelessWidget {
  const PressScaleRow({super.key, required this.child, required this.onTap, required this.label, this.minHeight = 76});
  final Widget child;
  final VoidCallback onTap;
  final String label;
  final double minHeight;

  @override
  Widget build(BuildContext context) => PressScale(
        onTap: onTap,
        scale: 0.99,
        focusRadius: AraRadii.small,
        semanticLabel: label,
        child: ExcludeSemantics(
          child: Container(
            constraints: BoxConstraints(minHeight: minHeight),
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AraColors.line))),
            child: child,
          ),
        ),
      );
}

class AraChip extends StatelessWidget {
  const AraChip(this.label, {super.key, this.selected = false, this.onTap, this.glyph, this.background, this.height = 34});
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final AraGlyph? glyph;
  final Color? background;
  final double height;

  @override
  Widget build(BuildContext context) {
    final chip = AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      constraints: BoxConstraints(minHeight: height),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: selected ? AraColors.ink : (background ?? AraColors.paper),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: selected ? AraColors.ink : AraColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (glyph != null) ...[
            AraIcon(glyph!, size: 15, color: selected ? AraColors.ivory : AraColors.ink),
            const SizedBox(width: 6),
          ],
          Flexible(child: Text(label, style: AraType.sans(12.5, weight: FontWeight.w600, color: selected ? AraColors.ivory : AraColors.ink))),
        ],
      ),
    );
    if (onTap == null) return chip;
    return PressScale(
      onTap: onTap,
      selected: selected,
      semanticLabel: label,
      scale: 0.95,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: math.max(0, (kTapTarget - height) / 2)),
        child: ExcludeSemantics(child: chip),
      ),
    );
  }
}

/// Tappable chips that wrap. Their touch areas (44 px) meet, so the lines look 10 px apart.
class ChipWrap extends StatelessWidget {
  const ChipWrap({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Wrap(spacing: 8, children: children);
}

/// One line of tappable chips that scrolls sideways and grows with the text size.
class ChipScroller extends StatelessWidget {
  const ChipScroller({super.key, required this.children, this.padding = EdgeInsets.zero});
  final List<Widget> children;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: padding,
        child: Row(children: [
          for (final (i, c) in children.indexed) ...[if (i > 0) const SizedBox(width: 8), c],
        ]),
      );
}

/// Two columns whose rows are at least as tall as [aspectRatio] gives, and grow when the text does.
/// With [equalHeights], the two cells of a row match (for cards with a visible edge).
class TwoUp extends StatelessWidget {
  const TwoUp({super.key, required this.children, required this.aspectRatio, this.spacing = 12, this.runSpacing = 12, this.equalHeights = false});
  final List<Widget> children;
  final double aspectRatio;
  final double spacing;
  final double runSpacing;
  final bool equalHeights;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final minHeight = (c.maxWidth - spacing) / 2 / aspectRatio;
        Widget row(int i) {
          final cells = Row(
            crossAxisAlignment: equalHeights ? CrossAxisAlignment.stretch : CrossAxisAlignment.start,
            children: [
              Expanded(child: children[i]),
              SizedBox(width: spacing),
              Expanded(child: i + 1 < children.length ? children[i + 1] : const SizedBox.shrink()),
            ],
          );
          return ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: equalHeights ? IntrinsicHeight(child: cells) : cells,
          );
        }

        return Column(children: [
          for (var i = 0; i < children.length; i += 2) ...[if (i > 0) SizedBox(height: runSpacing), row(i)],
        ]);
      });
}

/// Content that fills its space with a button pushed to the bottom, and scrolls when large text needs more room.
class FillOrScroll extends StatelessWidget {
  const FillOrScroll({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomScrollView(slivers: [SliverFillRemaining(hasScrollBody: false, child: child)]);
}

class StepBar extends StatelessWidget {
  const StepBar({super.key, required this.step, required this.of, this.label});
  final int step;
  final int of;
  final String? label;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 0; i < of; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    height: 4,
                    decoration: BoxDecoration(color: i < step ? AraColors.ink : AraColors.line, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
              ],
            ],
          ),
          if (label != null) ...[
            const SizedBox(height: 8),
            Text(label!, style: AraType.sans(12, weight: FontWeight.w700, color: AraColors.stone)),
          ],
        ],
      );
}

class StarRow extends StatelessWidget {
  const StarRow({super.key, this.stars = 5, this.size = 15});
  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '$stars out of 5 stars',
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 5; i++)
              CustomPaint(size: Size.square(size), painter: _StarPainter(i < stars ? AraColors.brassDeep : AraColors.line)),
          ],
        ),
      );
}

class _StarPainter extends CustomPainter {
  const _StarPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero), r = size.width * 0.46;
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final a = math.pi * (i / 5 - 0.5), d = i.isEven ? r : r * 0.46;
      final p = c + Offset(math.cos(a), math.sin(a)) * d;
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path..close(), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_StarPainter old) => old.color != color;
}

class HeatDots extends StatelessWidget {
  const HeatDots({super.key, required this.level});
  final int level;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '$level out of 5',
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 5; i++) ...[
              if (i > 0) const SizedBox(width: 4),
              Container(
                width: 22,
                height: 6,
                decoration: BoxDecoration(color: i < level ? AraColors.laterite : AraColors.line, borderRadius: BorderRadius.circular(3)),
              ),
            ],
          ],
        ),
      );
}

class QtyStepper extends StatelessWidget {
  const QtyStepper({super.key, required this.qty, required this.onMinus, required this.onPlus, required this.itemName});
  final int qty;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  final String itemName;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(border: Border.all(color: AraColors.line), borderRadius: BorderRadius.circular(999)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconTap(qty == 1 ? AraGlyph.close : AraGlyph.minus, label: qty == 1 ? 'Remove $itemName' : 'One fewer $itemName', onTap: onMinus, size: 16),
            Semantics(label: 'Quantity $qty', child: SizedBox(width: 18, child: Text('$qty', textAlign: TextAlign.center, style: AraType.sans(14, weight: FontWeight.w700)))),
            IconTap(AraGlyph.plus, label: 'One more $itemName', onTap: onPlus, size: 16),
          ],
        ),
      );
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.action, this.onAction, this.size = 26});
  final String title;
  final String? action;
  final VoidCallback? onAction;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: SerifTitle(title, size: size)),
          if (action != null)
            PressScale(
              onTap: onAction,
              semanticLabel: '$action: $title',
              child: Container(
                constraints: const BoxConstraints(minWidth: kTapTarget, minHeight: kTapTarget),
                padding: const EdgeInsets.symmetric(horizontal: 2),
                alignment: Alignment.centerRight,
                child: Text(action!, style: AraType.sans(13, weight: FontWeight.w700)),
              ),
            ),
        ],
      );
}

class AraField extends StatelessWidget {
  const AraField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.keyboardType,
    this.maxLines = 1,
    this.maxLength,
    this.onChanged,
    this.prefix,
    this.autofocus = false,
    this.textCapitalization = TextCapitalization.none,
    this.showLabel = true,
    this.style,
    this.obscure = false,
    this.autofill,
    this.onSubmitted,
    this.suffix,
  });
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final int maxLines;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final Widget? prefix;
  final bool autofocus;
  final TextCapitalization textCapitalization;
  final bool showLabel;
  final TextStyle? style;
  final bool obscure;
  final Iterable<String>? autofill;
  final ValueChanged<String>? onSubmitted;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(14));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabel) ...[
          Text(label.toUpperCase(), style: AraType.sans(12, weight: FontWeight.w700, letterSpacing: 0.7, color: AraColors.stone)),
          const SizedBox(height: 10),
        ],
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          maxLength: maxLength,
          autofocus: autofocus,
          onChanged: onChanged,
          textCapitalization: textCapitalization,
          obscureText: obscure,
          autocorrect: !obscure && keyboardType != TextInputType.emailAddress,
          enableSuggestions: !obscure,
          autofillHints: autofill,
          onSubmitted: onSubmitted,
          style: style ?? AraType.sans(16, color: AraColors.ink),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AraType.sans(16, color: AraColors.stone),
            semanticCounterText: maxLength == null ? null : '',
            labelText: showLabel ? null : label,
            floatingLabelBehavior: FloatingLabelBehavior.never,
            filled: true,
            fillColor: AraColors.paper,
            prefixIcon: prefix,
            suffixIcon: suffix,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            enabledBorder: const OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: AraColors.fieldLine)),
            focusedBorder: const OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: AraColors.ink, width: 1.5)),
            border: const OutlineInputBorder(borderRadius: radius),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────── Product pieces ───────────────────────────────

class FamilyPill extends StatelessWidget {
  const FamilyPill(this.scent, {super.key});
  final Scent scent;

  @override
  Widget build(BuildContext context) => SmallBadge(
        label: scent.family,
        glyph: scent.glyph,
        size: 10.5,
        padding: 8,
        color: AraColors.stone,
        background: AraColors.ivory,
      );
}

/// A 24 px pill laid over or beside other content. It grows up to 1.3× with the text size, then stops:
/// what it says is also in the text next to it.
class SmallBadge extends StatelessWidget {
  const SmallBadge({super.key, required this.label, this.glyph, this.size = 11, this.padding = 9, required this.color, required this.background});
  final String label;
  final AraGlyph? glyph;
  final double size;
  final double padding;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: Container(
          constraints: const BoxConstraints(minHeight: 24),
          padding: EdgeInsets.symmetric(horizontal: padding),
          decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(999)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (glyph != null) ...[AraIcon(glyph!, size: 13, color: color), const SizedBox(width: 4)],
              Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: AraType.sans(size, weight: FontWeight.w700, color: color))),
            ],
          ),
        ),
      );
}

/// Collection tile: bottle on paper, family pill, name and the sample price.
class ScentCard extends StatelessWidget {
  const ScentCard({super.key, required this.scent, required this.onTap, this.width});
  final Scent scent;
  final VoidCallback onTap;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final city = AppScope.of(context).city;
    return LayoutBuilder(builder: (context, c) {
      final w = width ?? c.maxWidth;
      return PressScale(
        onTap: onTap,
        scale: 0.98,
        focusRadius: AraRadii.tile,
        semanticLabel: '${scent.name}, ${scent.family}. Sample from ${money(bottlePrice(city, Volume.ml2, scent.id), city)}',
        child: ExcludeSemantics(
          child: SizedBox(
            width: w,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: w * 1.25,
                  decoration: BoxDecoration(color: AraColors.paper, borderRadius: AraRadii.tile, border: Border.all(color: AraColors.line)),
                  child: Stack(
                    children: [
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(padding: const EdgeInsets.only(bottom: 10), child: AraBottle(scent, height: w * 0.93)),
                      ),
                      Positioned(top: 10, left: 10, right: 10, child: Align(alignment: Alignment.topLeft, child: FamilyPill(scent))),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(scent.name, style: AraType.serif(17)),
                const SizedBox(height: 2),
                Text('Sample from ${money(bottlePrice(city, Volume.ml2, scent.id), city)}', style: AraType.sans(12.5, color: AraColors.stone)),
              ],
            ),
          ),
        ),
      );
    });
  }
}

/// A photo from `assets/photos`. Decorative: what it shows is always also said in text.
class AraPhoto extends StatelessWidget {
  const AraPhoto(this.name, {super.key, this.width, this.height, this.alignment = Alignment.center});
  final String name;
  final double? width, height;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => Image.asset(
        'assets/photos/$name.webp',
        width: width,
        height: height,
        fit: BoxFit.cover,
        alignment: alignment,
        excludeFromSemantics: true,
        frameBuilder: (_, child, frame, sync) => sync ? child : AnimatedOpacity(opacity: frame == null ? 0 : 1, duration: const Duration(milliseconds: 260), child: child),
      );
}

/// Indigo hero panel with the adire pattern behind its content.
class IndigoPanel extends StatelessWidget {
  const IndigoPanel({super.key, required this.child, this.radius = const BorderRadius.all(Radius.circular(26)), this.color = AraColors.ink, this.padding = EdgeInsets.zero, this.patternColor = AraColors.brassLight, this.patternOpacity = 0.1, this.photo, this.photoAlignment = Alignment.center});
  final Widget child;
  final BorderRadius radius;
  final Color color;
  final EdgeInsets padding;
  final Color patternColor;
  final double patternOpacity;

  /// Shown instead of the pattern, shaded so light text stays readable on it.
  final String? photo;
  final Alignment photoAlignment;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        // While a panel is under the status bar, its text turns light; it turns dark again once the panel scrolls away.
        value: SystemUiOverlayStyle.light,
        child: ClipRRect(
          borderRadius: radius,
          child: ColoredBox(
            color: color,
            child: Stack(
              children: [
                if (photo case final photo?) ...[
                  Positioned.fill(child: AraPhoto(photo, alignment: photoAlignment)),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [color.withValues(alpha: 0.62), color.withValues(alpha: 0.34), color.withValues(alpha: 0.88)],
                          stops: const [0, 0.42, 1],
                        ),
                      ),
                    ),
                  ),
                ] else
                  Positioned.fill(child: AdirePattern(color: patternColor, opacity: patternOpacity)),
                Padding(padding: padding, child: child),
              ],
            ),
          ),
        ),
      );
}
