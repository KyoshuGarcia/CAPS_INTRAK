import 'dart:math' as math;

import 'package:flutter/material.dart';

/// One continuous stride: contact, support, toe-off, heel recovery and reach.
/// Angles articulate fixed-length bones rather than stretching drawn limbs.
class GraduateStride {
  GraduateStride(double phase, {bool running = true}) {
    final t = (phase / (2 * math.pi)) % 1;
    thigh = running ? _angle(t, [.65, .1, -.65, -.8, .25, 1, .65]) : 0;
    final bend = running ? _angle(t, [.3, .4, .4, 1.7, 2, 1, .3]) : .08;
    knee = bone(Offset.zero, 9, thigh);
    ankle = bone(knee, 8.4, thigh - bend);
    footAngle = running ? _angle(t, [0, 0, -.35, -.8, -.5, .1, 0]) : 0;
  }

  late final double thigh, footAngle;
  late final Offset knee, ankle;

  static Offset bone(Offset start, double length, double angle) =>
      start + Offset(math.sin(angle), math.cos(angle)) * length;

  static double _angle(double t, List<double> values) {
    const times = [0.0, .18, .38, .55, .72, .88, 1.0];
    for (var i = 0; i < times.length - 1; i++) {
      if (t <= times[i + 1]) {
        final u = (t - times[i]) / (times[i + 1] - times[i]);
        final ease = u * u * (3 - 2 * u);
        return values[i] + (values[i + 1] - values[i]) * ease;
      }
    }
    return values.last;
  }
}

abstract final class GraduateRunner {
  static const _green = Color(0xff005b49);
  static const _rear = Color(0xff328f79);
  static const _gold = Color(0xffefbf17);

  static void paint(
    Canvas canvas, {
    required double phase,
    required bool running,
  }) {
    final front = GraduateStride(phase, running: running);
    final back = GraduateStride(phase + math.pi, running: running);
    final halfCycle = (phase / (2 * math.pi)) % .5;
    final flight = running && halfCycle > .38
        ? 1.8 * math.sin(math.pi * (halfCycle - .38) / .12)
        : 0.0;
    // The supporting sole meets the track; only flight lifts both feet.
    final hipY = -math.max(front.ankle.dy, back.ankle.dy) - 1.6 - flight;
    canvas.save();
    canvas.translate(-1, hipY);

    void stroke(List<Offset> points, Color color, double width) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke,
      );
    }

    void leg(GraduateStride pose, Color color) {
      stroke([Offset.zero, pose.knee, pose.ankle], color, 3.1);
      final toe =
          pose.ankle +
          Offset(
            2.8 * math.cos(pose.footAngle),
            2.8 * math.sin(pose.footAngle),
          );
      stroke([pose.ankle, toe], color, 2.7);
    }

    void arm(GraduateStride pose, Color color) {
      const shoulder = Offset(3, -13);
      // Arm moves opposite its same-side thigh, with a relaxed bent elbow.
      final angle = running ? -.15 - pose.thigh * .8 : .05;
      final elbow = GraduateStride.bone(shoulder, 6.4, angle);
      final hand = GraduateStride.bone(elbow, 5.5, angle + 1.8);
      stroke([shoulder, elbow], color, 4);
      stroke([elbow, hand], color, 2.8);
    }

    leg(back, _rear);
    arm(back, _rear);
    leg(front, _green);
    final flutter = running ? .7 * math.sin(phase - .5) : 0.0;
    // Longer, swept-back toga matches the reference silhouette.
    final gown = Path()
      ..moveTo(3, -16)
      ..cubicTo(-3, -17, -5, -11, -6, -7)
      ..quadraticBezierTo(-9, 2, -13 + flutter, 5)
      ..quadraticBezierTo(-6, 7, 4, 3)
      ..lineTo(6, -11)
      ..quadraticBezierTo(7, -15, 3, -16)
      ..close();
    canvas.drawPath(gown, Paint()..color = _green);
    stroke([const Offset(-4, -7), Offset(-8 + flutter, 3)], _rear, .8);
    stroke(
      [const Offset(2, -15), const Offset(4, -10), const Offset(7, -15)],
      _gold,
      1.3,
    );
    arm(front, _green);

    // Green profile, white collar separation, flat mortarboard and gold tassel.
    canvas.drawCircle(const Offset(5, -21), 4.1, Paint()..color = _green);
    final cap = Path()
      ..moveTo(-2, -27)
      ..lineTo(5, -30)
      ..lineTo(13, -27)
      ..lineTo(5, -23)
      ..close();
    canvas.drawPath(cap, Paint()..color = _green);
    stroke(
      [const Offset(1, -25), const Offset(5, -23), const Offset(9, -25)],
      Colors.white,
      .55,
    );
    final tassel = running ? .6 * math.sin(phase - .8) : 0.0;
    stroke([const Offset(12, -27), Offset(12 + tassel, -21)], _gold, .9);
    stroke([Offset(12 + tassel, -21), Offset(12 + tassel, -19)], _gold, 1.5);
    canvas.restore();
  }
}

