import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/ara_theme.dart';
import '../theme/motion.dart';

/// Tap target that dips to [scale] on press and springs back (press spring 520/28).
/// Keyboard and screen-reader activation work through [FocusableActionDetector].
class PressScale extends StatefulWidget {
  const PressScale({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.97,
    this.focusRadius = const BorderRadius.all(Radius.circular(999)),
    this.semanticLabel,
    this.selected,
    this.isButton = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final BorderRadius focusRadius;
  final String? semanticLabel;
  final bool? selected;
  final bool isButton;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController.unbounded(vsync: this, value: 1);
  bool _focused = false;

  void _to(double v) {
    if (AraMotion.reduced(context)) {
      _c.value = v;
      return;
    }
    _c.animateWith(SpringSimulation(AraMotion.press, _c.value, v, _c.velocity));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _activate() {
    final onTap = widget.onTap;
    if (onTap == null) return;
    HapticFeedback.selectionClick();
    onTap();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      container: widget.isButton, // its own stop for screen readers, so Back isn't read as part of the page title
      button: widget.isButton,
      enabled: enabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) {
            _activate();
            return null;
          }),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: enabled ? (_) => _to(widget.scale) : null,
          onTapUp: enabled ? (_) => _to(1) : null,
          onTapCancel: enabled ? () => _to(1) : null,
          onTap: enabled ? _activate : null,
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, child) => Transform.scale(scale: _c.value, child: child),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: widget.focusRadius,
                border: _focused ? Border.all(color: AraColors.brass, width: 2) : null,
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
