import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'splash_motion.dart';
import 'graduate_runner.dart';

class GraduateLoader extends StatelessWidget {
  const GraduateLoader({
    super.key,
    required this.progress,
    required this.reduced,
  });
  final double progress;
  final bool reduced;
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Starting INTRAK',
    value: '${(progress * 100).round()}%',
    child: CustomPaint(
      painter: GraduateLoaderPainter(progress: progress, reduced: reduced),
      size: const Size(double.infinity, 62),
    ),
  );
}

/// A small graduate silhouette; geometry is drawn in logical pixels.
class GraduateLoaderPainter extends CustomPainter {
  GraduateLoaderPainter({required this.progress, required this.reduced});
  final double progress;
  final bool reduced;
  static const green = Color(0xff006448),
      dark = Color(0xff004d3e),
      gold = Color(0xffefbf17);

  @override
  void paint(Canvas canvas, Size size) {
    const edge = 22.0;
    final y = size.height - 5, width = math.max(0.0, size.width - edge * 2);
    final track = Rect.fromLTWH(edge, y, width, 4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(track, const Radius.circular(2)),
      Paint()..color = const Color(0xffdfebe6),
    );
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(edge, y, width * progress, 4));
    canvas.drawRRect(
      RRect.fromRectAndRadius(track, const Radius.circular(2)),
      Paint()
        ..shader = const LinearGradient(
          colors: [dark, Color(0xff008b60), gold],
          stops: [0, .70, 1],
        ).createShader(track),
    );
    canvas.restore();

    // The runner follows measured loading progress; its pose is continuous.
    if (progress < 1 || reduced) {
      canvas.save();
      canvas.translate(edge + width * progress, y);
      canvas.scale(.88);
      GraduateRunner.paint(
        canvas,
        phase: SplashMotion.stride(progress),
        running: !reduced && progress > 0,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(GraduateLoaderPainter old) =>
      progress != old.progress || reduced != old.reduced;
}
