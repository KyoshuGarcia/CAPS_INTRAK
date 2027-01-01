import 'dart:math' as math;

import 'package:flutter/animation.dart';

/// All values are functions of elapsed controller time, not rendered frames.
abstract final class SplashMotion {
  static const duration = Duration(milliseconds: 3700);
  static const transition = Duration(milliseconds: 320);
  static final arrowRise = Tween<double>(begin: 100, end: 0);
  static final capDrop = Tween<double>(begin: -110, end: 0);
  static double arrows(double t) =>
      const Interval(.02, .18, curve: Curves.easeOutCubic).transform(t);
  static double cap(double t) =>
      const Interval(.10, .27, curve: Curves.easeOutCubic).transform(t);
  static double orbit(double t) =>
      const Interval(.20, .37, curve: Curves.easeInOutCubic).transform(t);
  static double track(double t) => const Interval(.18, .90).transform(t);
  static double progress(double time, double work, {required bool reduced}) =>
      reduced ? work : math.min(track(time), work);
  // Five full strides over the 2.66-second travel (about 3.75 steps/second).
  static double stride(double progress) => progress * math.pi * 10;
}
