/// Autivo animation durations and curves.
library;

import 'package:flutter/widgets.dart';

abstract class AppMotion {
  const AppMotion._();

  static const Duration instant = Duration(milliseconds: 100);
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 450);
  static const Duration deliberate = Duration(milliseconds: 600);

  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;
  static const Curve emphasized = Curves.easeOutBack;
  static const Curve smooth = Curves.easeInOutCubic;
  static const Curve bounce = Curves.easeOutBack;
}

/// Convenience automotive easing presets.
class AutomotiveCurves {
  const AutomotiveCurves._();

  static const Curve cardEnter = Curves.easeOutCubic;
  static const Curve buttonPress = Curves.easeInOutCubic;
  static const Curve progressive = Curves.easeOutCubic;
  static const Curve bounce = Curves.easeOutBack;
}
