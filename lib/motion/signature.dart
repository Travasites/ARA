import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/ara_theme.dart';
import '../theme/motion.dart';
import '../ui/art/art.dart';
import '../ui/icons/ara_icon.dart';

// ═══════════════════════════ 01 · Seal ═══════════════════════════

enum SealMode { reveal, stamp }

/// Splash: the wax seal presses in and settles, then a brass glint runs across it.
/// Order confirmed: the seal stamps shut with a haptic tap.
class SealReveal extends StatefulWidget {
  const SealReveal({super.key, this.size = 168, this.mode = SealMode.reveal, this.onComplete});
  final double size;
  final SealMode mode;
  final VoidCallback? onComplete;

  @override
  State<SealReveal> createState() => _SealRevealState();
}

class _SealRevealState extends State<SealReveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.mode == SealMode.reveal ? const Duration(milliseconds: 1700) : const Duration(milliseconds: 700),
  );
  bool _started = false;
  bool _buzzed = false;
  late final bool _reveal = widget.mode == SealMode.reveal;
  late final double _sealEnd = _reveal ? 1100 / 1700 : 1.0;
  late final CurvedAnimation _body = CurvedAnimation(parent: _c, curve: Interval(0, _sealEnd, curve: _reveal ? AraMotion.emphasized : Curves.easeOutCubic));
  late final CurvedAnimation _glint = CurvedAnimation(parent: _c, curve: Interval(_sealEnd, 1, curve: Curves.easeInOut));
  late final CurvedAnimation _fade = CurvedAnimation(parent: _c, curve: Interval(0, _reveal ? 0.25 : 0.3));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (AraMotion.reduced(context)) {
      _c.value = 1;
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.onComplete?.call());
      return;
    }
    _c.addListener(() {
      if (widget.mode == SealMode.stamp && !_buzzed && _c.value > 0.55) {
        _buzzed = true;
        HapticFeedback.mediumImpact();
      }
    });
    _c.forward().whenComplete(() {
      if (mounted) widget.onComplete?.call();
    });
  }

  @override
  void dispose() {
    _body.dispose();
    _glint.dispose();
    _fade.dispose();
    _c.dispose();
    super.dispose();
  }

  static final _revealScale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.6, end: 1.04), weight: 60),
    TweenSequenceItem(tween: Tween(begin: 1.04, end: 1.0), weight: 40),
  ]);
  static final _revealTurn = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: -8.0, end: 1.0), weight: 60),
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 40),
  ]);
  static final _stampScale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1.6, end: 0.94), weight: 55),
    TweenSequenceItem(tween: Tween(begin: 0.94, end: 1.0), weight: 45),
  ]);
  static final _stampTurn = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: -14.0, end: 2.0), weight: 55),
    TweenSequenceItem(tween: Tween(begin: 2.0, end: 0.0), weight: 45),
  ]);

  @override
  Widget build(BuildContext context) {
    final reveal = _reveal;
    final body = _body;
    final glint = _glint;
    final fade = _fade;
    final k = widget.size / 168;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = body.value;
        final scale = reveal ? _revealScale.transform(t) : _stampScale.transform(t);
        final deg = reveal ? _revealTurn.transform(t) : _stampTurn.transform(t);
        return Opacity(
          opacity: fade.value,
          child: Transform.rotate(
            angle: deg * math.pi / 180,
            child: Transform.scale(
              scale: scale,
              child: ClipOval(
                child: SizedBox.square(
                  dimension: widget.size,
                  child: Stack(
                    children: [
                      child!,
                      if (reveal && glint.value > 0 && glint.value < 1)
                        Positioned(
                          top: -20 * k,
                          left: widget.size / 2 + (-140 + 300 * glint.value) * k,
                          child: Transform.rotate(
                            angle: 20 * math.pi / 180,
                            child: Container(width: 26 * k, height: 220 * k, color: const Color(0x59FFECC8)),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
      child: SealMark(size: widget.size),
    );
  }
}

// ═══════════════════════════ 02 · Mist ═══════════════════════════

/// Add to bag: six droplets drift from the atomiser button into the bag icon,
/// then [onArrive] runs (which bumps the count and pops the badge).
abstract final class MistFlight {
  static Offset? _center(GlobalKey key) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) return null;
    return box.localToGlobal(box.size.center(Offset.zero));
  }

  static Future<void> launch(BuildContext context, {required GlobalKey from, required GlobalKey to, required VoidCallback onArrive}) {
    final start = _center(from);
    final end = _center(to);
    if (AraMotion.reduced(context) || start == null || end == null) {
      onArrive();
      return Future.value();
    }
    final overlay = Overlay.of(context, rootOverlay: true);
    final box = overlay.context.findRenderObject() as RenderBox?;
    final s = box?.globalToLocal(start) ?? start;
    final e = box?.globalToLocal(end) ?? end;
    final done = Completer<void>();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _MistLayer(
        start: s,
        end: e,
        onDone: () {
          entry.remove();
          onArrive();
          done.complete();
        },
      ),
    );
    overlay.insert(entry);
    return done.future;
  }
}

class _MistLayer extends StatefulWidget {
  const _MistLayer({required this.start, required this.end, required this.onDone});
  final Offset start;
  final Offset end;
  final VoidCallback onDone;

  @override
  State<_MistLayer> createState() => _MistLayerState();
}

class _MistLayerState extends State<_MistLayer> with SingleTickerProviderStateMixin {
  static const _count = 6;
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: AraMotion.mist + AraMotion.mistStagger * (_count - 1),
  );

  @override
  void initState() {
    super.initState();
    _c.forward().whenComplete(widget.onDone);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Offset _bezier(Offset a, Offset c, Offset b, double t) {
    final u = 1 - t;
    return a * (u * u) + c * (2 * u * t) + b * (t * t);
  }

  @override
  Widget build(BuildContext context) {
    final total = _c.duration!.inMilliseconds;
    final travel = AraMotion.mist.inMilliseconds;
    final mid = Offset.lerp(widget.start, widget.end, 0.5)!;
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final dots = <Widget>[];
          for (var i = 0; i < _count; i++) {
            final raw = ((_c.value * total - i * AraMotion.mistStagger.inMilliseconds) / travel).clamp(0.0, 1.0);
            if (raw <= 0 || raw >= 1) continue;
            final t = Curves.easeOutCubic.transform(raw);
            final ctrl = mid + Offset((i - 2.5) * 10, -90 - i * 6);
            final p = _bezier(widget.start, ctrl, widget.end, t);
            final size = 9 - 6 * t;
            final opacity = raw < 0.15 ? raw / 0.15 : (raw > 0.7 ? (1 - raw) / 0.3 : 1.0);
            dots.add(Positioned(
              left: p.dx - size / 2,
              top: p.dy - size / 2,
              child: Opacity(
                opacity: opacity.clamp(0.0, 1.0),
                child: Container(
                  width: size,
                  height: size,
                  decoration: const BoxDecoration(color: AraColors.brassLight, shape: BoxShape.circle),
                ),
              ),
            ));
          }
          return Stack(children: dots);
        },
      ),
    );
  }
}

/// Count badge that pops (spring 340/16) whenever [count] goes up.
class BagBadge extends StatefulWidget {
  const BagBadge({super.key, required this.count, required this.child, this.offset = const Offset(-8, -4)});
  final int count;
  final Widget child;
  final Offset offset;

  @override
  State<BagBadge> createState() => _BagBadgeState();
}

class _BagBadgeState extends State<BagBadge> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController.unbounded(vsync: this, value: 1);

  @override
  void didUpdateWidget(BagBadge old) {
    super.didUpdateWidget(old);
    if (widget.count > old.count && !AraMotion.reduced(context)) {
      _c.animateWith(SpringSimulation(AraMotion.pop, 1, 1, 7));
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        widget.child,
        if (widget.count > 0)
          Positioned(
            top: widget.offset.dy,
            right: widget.offset.dx,
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, child) => Transform.scale(scale: _c.value, child: child),
              child: Container(
                constraints: const BoxConstraints(minWidth: 18),
                height: 18,
                padding: const EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(color: AraColors.laterite, borderRadius: BorderRadius.circular(9)),
                alignment: Alignment.center,
                // Fixed 18 px dot: the count is also in the tab's or button's label.
                child: Text('${widget.count}', textScaler: TextScaler.noScaling, style: AraType.sans(10.5, weight: FontWeight.w700, color: const Color(0xFFFFFFFF))),
              ),
            ),
          ),
      ],
    );
  }
}

// ═══════════════════════════ 03 · Note rise ═══════════════════════════

/// Rises into place once, after `index × 80 ms`. Reduce motion: a 160 ms fade.
class RiseIn extends StatefulWidget {
  const RiseIn({super.key, required this.child, this.index = 0, this.distance = 24});
  final Widget child;
  final int index;
  final double distance;

  @override
  State<RiseIn> createState() => _RiseInState();
}

class _RiseInState extends State<RiseIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: AraMotion.slow);
  late final CurvedAnimation _curve = CurvedAnimation(parent: _c, curve: AraMotion.emphasized);
  bool _reduced = false;
  bool _started = false;
  Timer? _delay;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _reduced = AraMotion.reduced(context);
    if (_reduced) _c.duration = AraMotion.fast;
    _delay = Timer(_reduced ? Duration.zero : AraMotion.stagger * widget.index, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _delay?.cancel();
    _curve.dispose();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      builder: (context, child) => Opacity(
        opacity: _c.value,
        child: Transform.translate(offset: Offset(0, _reduced ? 0 : (1 - _curve.value) * widget.distance), child: child),
      ),
      child: widget.child,
    );
  }
}

// ═══════════════════════════ 04 · Heat shimmer ═══════════════════════════

/// A gentle heat haze: three sine lines drifting left, 0 px at 24°C up to 3 px at 35°C.
class HeatShimmer extends StatefulWidget {
  const HeatShimmer({super.key, required this.temperature, this.color = AraColors.brassLight, this.opacity = 0.5, this.lines = 3});
  final double temperature;
  final Color color;
  final double opacity;
  final int lines;

  @override
  State<HeatShimmer> createState() => _HeatShimmerState();
}

class _HeatShimmerState extends State<HeatShimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 3200));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AraMotion.reduced(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final amp = ((widget.temperature - 24) / 11).clamp(0.0, 1.0) * 3;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: CustomPaint(
          size: Size.infinite,
          painter: _HeatPainter(_c, amp, widget.color.withValues(alpha: widget.opacity), widget.lines),
        ),
      ),
    );
  }
}

class _HeatPainter extends CustomPainter {
  _HeatPainter(this.phase, this.amp, this.color, this.lines) : super(repaint: phase);
  final Animation<double> phase;
  final double amp;
  final Color color;
  final int lines;

  @override
  void paint(Canvas canvas, Size size) {
    const wave = 80.0;
    final shift = phase.value * wave;
    for (var l = 0; l < lines; l++) {
      final y0 = size.height * (0.3 + 0.18 * l);
      final p = Path();
      for (var x = -wave; x <= size.width + wave; x += 4) {
        final y = y0 + math.sin((x + shift + l * 20) / wave * 2 * math.pi) * (amp + 0.6);
        if (x == -wave) {
          p.moveTo(x, y);
        } else {
          p.lineTo(x, y);
        }
      }
      canvas.drawPath(
        p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = color.withValues(alpha: color.a * (1 - l * 0.25)),
      );
    }
  }

  @override
  bool shouldRepaint(_HeatPainter old) => old.amp != amp || old.color != color || old.lines != lines;
}

// ═══════════════════════════ 05 · Verify sweep ═══════════════════════════

/// A brass ring sweeps while the camera looks; when [found] turns true the sweep
/// stops and a lagoon tick stamps in with a haptic tap.
class VerifySweep extends StatefulWidget {
  const VerifySweep({super.key, required this.found, required this.child, this.size = 270});
  final bool found;
  final Widget child;
  final double size;

  @override
  State<VerifySweep> createState() => _VerifySweepState();
}

class _VerifySweepState extends State<VerifySweep> with TickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400));
  late final AnimationController _tick = AnimationController.unbounded(vsync: this, value: 0);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.found && !AraMotion.reduced(context) && !_sweep.isAnimating) _sweep.repeat();
  }

  @override
  void didUpdateWidget(VerifySweep old) {
    super.didUpdateWidget(old);
    if (widget.found && !old.found) {
      _sweep.stop();
      HapticFeedback.mediumImpact();
      if (AraMotion.reduced(context)) {
        _tick.value = 1;
      } else {
        _tick.animateWith(SpringSimulation(AraMotion.pop, 0, 1, 0));
      }
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    _tick.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          RotationTransition(
            turns: _sweep,
            child: CustomPaint(size: Size.square(widget.size), painter: _RingPainter(found: widget.found)),
          ),
          widget.child,
          if (widget.found)
            AnimatedBuilder(
              animation: _tick,
              builder: (context, child) => Transform.scale(scale: _tick.value.clamp(0.0, 1.4), child: child),
              child: Container(
                width: widget.size * 0.3,
                height: widget.size * 0.3,
                decoration: const BoxDecoration(color: AraColors.lagoon, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: AraIcon(AraGlyph.check, size: widget.size * 0.15, color: const Color(0xFFFFFFFF), strokeWidth: 2.4),
              ),
            ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.found});
  final bool found;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 4;
    canvas.drawCircle(c, r, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = AraColors.brassLight.withValues(alpha: 0.25));
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -math.pi / 2,
      found ? 2 * math.pi : math.pi / 3,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..color = found ? AraColors.lagoon : AraColors.brassLight,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.found != found;
}

// ═══════════════════════════ 07 · Countdown ═══════════════════════════

/// Brass ring counting down the one-time transfer window; laterite in the last two minutes.
class CountdownRing extends StatefulWidget {
  const CountdownRing({super.key, required this.deadline, this.window = const Duration(minutes: 30), this.size = 196, this.onExpired});
  final DateTime deadline;
  final Duration window;
  final double size;
  final VoidCallback? onExpired;

  @override
  State<CountdownRing> createState() => _CountdownRingState();
}

class _CountdownRingState extends State<CountdownRing> {
  Timer? _timer;
  bool _fired = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {});
      if (_left == Duration.zero && !_fired) {
        _fired = true;
        widget.onExpired?.call();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Duration get _left {
    final d = widget.deadline.difference(DateTime.now());
    return d.isNegative ? Duration.zero : d;
  }

  @override
  Widget build(BuildContext context) {
    final left = _left;
    final frac = (left.inMilliseconds / widget.window.inMilliseconds).clamp(0.0, 1.0);
    final urgent = left < const Duration(minutes: 2);
    final mm = left.inMinutes.toString().padLeft(2, '0');
    final ss = (left.inSeconds % 60).toString().padLeft(2, '0');
    return Semantics(
      label: '$mm minutes $ss seconds left to transfer',
      child: SizedBox.square(
        dimension: widget.size,
        child: CustomPaint(
          painter: _CountdownPainter(frac, urgent ? AraColors.laterite : AraColors.brass),
          child: Center(
            child: ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('$mm:$ss', style: AraType.serif(40, color: AraColors.ink)),
                      Text('left to transfer', style: AraType.sans(12, color: AraColors.stone)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CountdownPainter extends CustomPainter {
  _CountdownPainter(this.fraction, this.color);
  final double fraction;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 10;
    canvas.drawCircle(c, r, Paint()..style = PaintingStyle.stroke..strokeWidth = 8..color = AraColors.line);
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -math.pi / 2,
      2 * math.pi * fraction,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_CountdownPainter old) => old.fraction != fraction || old.color != color;
}

// ═══════════════════════════ Skeleton ═══════════════════════════

/// Loading placeholder with a slow shimmer (still under Reduce motion).
class SkeletonBox extends StatefulWidget {
  const SkeletonBox({super.key, this.width, required this.height, this.radius = 16});
  final double? width;
  final double height;
  final double radius;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!AraMotion.reduced(context) && !_c.isAnimating) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final x = -1.5 + 3 * _c.value;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(x - 1, 0),
              end: Alignment(x + 1, 0),
              colors: const [Color(0xFFEDE5D8), Color(0xFFF7F2EA), Color(0xFFEDE5D8)],
            ),
          ),
        );
      },
    );
  }
}
