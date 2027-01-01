import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'splash_motion.dart';

/// The supplied JPEG is sampled directly: no recoloring, tracing, or stretching.
/// Masks separate the cap, arrow cluster, and orbit in the 2048-square source.
class IntrakLogoPainter extends CustomPainter {
  IntrakLogoPainter({
    required this.image,
    required this.reveal,
    required this.reduced,
  }) : super(repaint: reveal);
  final ui.Image image;
  final Animation<double> reveal;
  final bool reduced;

  static final _cap = Path()
    ..moveTo(340, 100)
    ..lineTo(1760, 100)
    ..lineTo(1760, 700)
    ..lineTo(1695, 730)
    ..lineTo(1720, 1035)
    ..lineTo(1535, 1035)
    ..lineTo(1535, 665)
    ..lineTo(1455, 700)
    ..lineTo(1455, 1000)
    ..lineTo(1030, 748)
    ..lineTo(630, 1000)
    ..lineTo(620, 710)
    ..lineTo(340, 585)
    ..close();
  static final _arrows = Path()
    ..moveTo(1030, 760)
    ..lineTo(1455, 1010)
    ..lineTo(1455, 1195)
    ..lineTo(1510, 1245)
    ..lineTo(1500, 1280)
    ..lineTo(1380, 1355)
    ..lineTo(1180, 1455)
    ..lineTo(975, 1530)
    ..lineTo(790, 1545)
    ..lineTo(505, 1520)
    ..lineTo(505, 1320)
    ..lineTo(620, 1230)
    ..lineTo(620, 1010)
    ..close();
  static final _orbit = Path.combine(
    PathOperation.difference,
    Path()..addRect(const Rect.fromLTWH(0, 0, 2048, 2048)),
    Path.combine(PathOperation.union, _cap, _arrows),
  );
  static const _artBounds = Rect.fromLTRB(145, 145, 1930, 1800);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / _artBounds.width;
    canvas.save();
    canvas.scale(scale);
    canvas.translate(-_artBounds.left, -_artBounds.top);
    final t = reduced ? 1.0 : reveal.value;
    if (t >= .37) {
      _image(canvas, 1);
    } else {
      final arrows = SplashMotion.arrows(t),
          cap = SplashMotion.cap(t),
          orbit = SplashMotion.orbit(t);
      _layer(
        canvas,
        _arrows,
        arrows,
        Offset(0, SplashMotion.arrowRise.transform(arrows)),
      );
      _layer(canvas, _cap, cap, Offset(0, SplashMotion.capDrop.transform(cap)));
      if (orbit > 0) {
        canvas.save();
        canvas.clipRect(Rect.fromLTRB(0, 0, 2048 * orbit, 2048));
        _layer(canvas, _orbit, 1, Offset.zero);
        canvas.restore();
      }
    }
    canvas.restore();
  }

  void _layer(Canvas canvas, Path mask, double opacity, Offset offset) {
    if (opacity <= 0) return;
    canvas.save();
    canvas.translate(offset.dx, offset.dy);
    canvas.clipPath(mask);
    _image(canvas, opacity);
    canvas.restore();
  }

  void _image(Canvas canvas, double opacity) => canvas.drawImageRect(
    image,
    Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
    const Rect.fromLTWH(0, 0, 2048, 2048),
    Paint()
      ..color = Color.fromRGBO(255, 255, 255, opacity)
      ..filterQuality = FilterQuality.low,
  );

  @override
  bool shouldRepaint(IntrakLogoPainter old) =>
      image != old.image || reduced != old.reduced || reveal != old.reveal;
}
