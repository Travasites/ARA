import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

import '../state/app_state.dart';

/// Motion tokens from the Motion board on the design canvas.
abstract final class AraMotion {
  static const fast = Duration(milliseconds: 160);
  static const base = Duration(milliseconds: 260);
  static const slow = Duration(milliseconds: 420);
  static const seal = Duration(milliseconds: 1100);
  static const stagger = Duration(milliseconds: 80);
  static const mist = Duration(milliseconds: 700);
  static const mistStagger = Duration(milliseconds: 40);

  /// Enter curve: quick start, long gentle settle.
  static const emphasized = Cubic(0.05, 0.7, 0.1, 1.0);
  static const standard = Curves.easeOutCubic;
  static const exit = Curves.easeInCubic;

  static const press = SpringDescription(mass: 1, stiffness: 520, damping: 28);
  static const pop = SpringDescription(mass: 1, stiffness: 340, damping: 16);
  static const settle = SpringDescription(mass: 1, stiffness: 300, damping: 22);

  /// True when the system asks for less motion or the user turned on
  /// Settings › Reduce motion. Every signature animation has a still version.
  static bool reduced(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return true;
    return AppScope.maybeRead(context)?.reduceMotion ?? false;
  }
}
