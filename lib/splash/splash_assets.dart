import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Caller owns and disposes the returned image. One decode serves all layers.
Future<ui.Image> loadIntrakLogo() async {
  final bytes = await rootBundle.load('assets/brand/intrak-mark.jpg');
  final codec = await ui.instantiateImageCodec(
    bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
    targetWidth: 1024,
  );
  final ui.Image source;
  try {
    source = (await codec.getNextFrame()).image;
  } finally {
    codec.dispose();
  }
  try {
    final bytes = (await source.toByteData(
      format: ui.ImageByteFormat.rawRgba,
    ))!;
    // Remove only near-white, neutral JPEG paper; colored artwork is unchanged.
    // This runs once off the UI isolate on mobile, not during animation frames.
    final pixels = await compute(clearLogoPaper, bytes.buffer.asUint8List());
    final buffer = await ui.ImmutableBuffer.fromUint8List(pixels);
    final descriptor = ui.ImageDescriptor.raw(
      buffer,
      width: source.width,
      height: source.height,
      pixelFormat: ui.PixelFormat.rgba8888,
    );
    try {
      final clean = await descriptor.instantiateCodec();
      try {
        return (await clean.getNextFrame()).image;
      } finally {
        clean.dispose();
      }
    } finally {
      descriptor.dispose();
      buffer.dispose();
    }
  } finally {
    source.dispose();
  }
}

Uint8List clearLogoPaper(Uint8List pixels) {
  for (var i = 0; i < pixels.length; i += 4) {
    final r = pixels[i], g = pixels[i + 1], b = pixels[i + 2];
    if (r > 240 &&
        g > 240 &&
        b > 240 &&
        (r - g).abs() < 12 &&
        (r - b).abs() < 12 &&
        (g - b).abs() < 12) {
      pixels[i] = pixels[i + 1] = pixels[i + 2] = pixels[i + 3] = 0;
    }
  }
  return pixels;
}
