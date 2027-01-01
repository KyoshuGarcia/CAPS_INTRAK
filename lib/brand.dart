import 'dart:math' as math;

import 'package:flutter/material.dart';

const pine = Color(0xff182d25);
const ink = Color(0xff18241f);
const muted = Color(0xff728078);
const paper = Colors.white;
const gold = Color(0xffffce56);

class Brand extends StatelessWidget {
  const Brand({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox.square(
            dimension: 42,
            child: Transform.scale(
              scale: 1.3,
              child: Image.asset(
                'assets/brand/intrak-mark.jpg',
                excludeFromSemantics: true,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'intrak',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w500,
            letterSpacing: -1.3,
            color: pine,
          ),
        ),
      ],
    );
  }
}

// A contour map of three ridges with a gold trail leading to the summit.
class TrailMap extends CustomPainter {
  const TrailMap(this.stage);
  final int stage;

  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.scale(size.width / 340, size.height / 230);
    final base = Paint();
    c.drawRect(
      const Rect.fromLTWH(0, 0, 340, 230),
      base..color = const Color(0xff0e493b),
    );
    final lines = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .85
      ..color = const Color(0xff36705a);
    for (var i = -12; i < 17; i++) {
      final path = Path();
      for (var x = -4; x <= 346; x += 4) {
        final y =
            i * 11 +
            34 * math.sin(x / 48 + i * .095) +
            14 * math.cos(x / 26 - i * .07);
        if (x == -4) {
          path.moveTo(x.toDouble(), y);
        } else {
          path.lineTo(x.toDouble(), y);
        }
      }
      c.drawPath(path, lines);
    }
    c.drawCircle(const Offset(256, 68), 34, base..color = gold);
    final back = Path()
      ..moveTo(0, 150)
      ..quadraticBezierTo(50, 125, 88, 143)
      ..cubicTo(148, 167, 171, 68, 233, 76)
      ..quadraticBezierTo(284, 82, 340, 51)
      ..lineTo(340, 230)
      ..lineTo(0, 230)
      ..close();
    c.drawPath(back, base..color = const Color(0xff79a78b));
    final middle = Path()
      ..moveTo(0, 128)
      ..cubicTo(63, 100, 78, 108, 129, 135)
      ..cubicTo(199, 176, 249, 86, 340, 92)
      ..lineTo(340, 230)
      ..lineTo(0, 230)
      ..close();
    c.drawPath(middle, base..color = const Color(0xff397b62));
    final front = Path()
      ..moveTo(0, 184)
      ..cubicTo(68, 135, 119, 171, 175, 164)
      ..cubicTo(240, 159, 261, 116, 340, 132)
      ..lineTo(340, 230)
      ..lineTo(0, 230)
      ..close();
    c.drawPath(front, base..color = const Color(0xff164c3c));
    for (var i = 0; i < 6; i++) {
      final d = i * 8.0;
      final contour = Path()
        ..moveTo(-10, 199 + d)
        ..cubicTo(65, 146 + d, 115, 183 + d, 174, 174 + d)
        ..cubicTo(242, 167 + d, 269, 129 + d, 350, 143 + d);
      c.drawPath(contour, lines);
    }
    final trail = Path()
      ..moveTo(54, 239)
      ..cubicTo(52, 193, 157, 204, 154, 178)
      ..cubicTo(151, 158, 114, 163, 127, 147)
      ..cubicTo(141, 130, 210, 137, 208, 115)
      ..cubicTo(206, 99, 190, 102, 205, 91)
      ..quadraticBezierTo(217, 82, 227, 77);
    c.drawPath(
      trail,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = gold,
    );
    final stops = [
      const Offset(154, 178),
      const Offset(208, 115),
      const Offset(227, 77),
    ];
    for (var i = 0; i < 3; i++) {
      c.drawCircle(stops[i], i == stage ? 6 : 4, base..color = paper);
      c.drawCircle(stops[i], i == stage ? 3 : 2, base..color = pine);
    }
    c.drawLine(
      const Offset(227, 75),
      const Offset(227, 49),
      Paint()
        ..color = paper
        ..strokeWidth = 2,
    );
    c.drawPath(
      Path()
        ..moveTo(228, 49)
        ..lineTo(246, 53)
        ..lineTo(228, 60)
        ..close(),
      base..color = gold,
    );
    c.restore();
  }

  @override
  bool shouldRepaint(TrailMap oldDelegate) => stage != oldDelegate.stage;
}

class PrimaryAction extends StatelessWidget {
  const PrimaryAction(this.label, this.onTap, {super.key});
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onTap,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [Flexible(child: Text(label))],
    ),
  );
}

class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 490),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
            children: children,
          ),
        ),
      ),
    ),
  );
}
