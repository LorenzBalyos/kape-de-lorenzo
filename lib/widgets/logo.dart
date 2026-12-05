import 'package:flutter/material.dart';

/// Kape De Lorenzo logo mark: a geometric triangle cup with a looped handle
/// and a ribbon of steam that rises out of it, carving an "S" through the
/// cup. Drawn in code so it stays crisp at any size and can be recolored.
class LogoMark extends StatelessWidget {
  const LogoMark({super.key, this.size = 40, this.color = kLogoColor});

  /// The brand's deep coffee-maroon.
  static const kLogoColor = Color(0xFF6B2E28);

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _LogoPainter(color)),
    );
  }
}

const kLogoColor = LogoMark.kLogoColor;

class _LogoPainter extends CustomPainter {
  _LogoPainter(this.color);
  final Color color;

  /// The main steam ribbon: from the bottom of the cup up past the rim.
  Path _steam(double s) => Path()
    ..moveTo(0.5 * s, 0.9 * s)
    ..cubicTo(0.6 * s, 0.72 * s, 0.38 * s, 0.6 * s, 0.5 * s, 0.44 * s)
    ..cubicTo(0.6 * s, 0.31 * s, 0.68 * s, 0.22 * s, 0.6 * s, 0.04 * s);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final ink = Paint()
      ..color = color
      ..isAntiAlias = true;

    canvas.saveLayer(Offset.zero & size, Paint());

    // Inverted-triangle cup.
    final cup = Path()
      ..moveTo(0.14 * s, 0.42 * s)
      ..lineTo(0.86 * s, 0.42 * s)
      ..lineTo(0.5 * s, 0.96 * s)
      ..close();
    canvas.drawPath(cup, ink);

    // Looped handle on the left side.
    canvas.drawArc(
      Rect.fromCircle(center: Offset(0.22 * s, 0.6 * s), radius: 0.13 * s),
      1.35,
      3.6,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.075 * s,
    );

    // The steam carves a gap through the cup...
    canvas.drawPath(
      _steam(s),
      Paint()
        ..blendMode = BlendMode.clear
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.13 * s,
    );
    canvas.restore();

    // ...and rises out of it as a ribbon that thins towards the top.
    final ribbon = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final metric = _steam(s).computeMetrics().first;
    const steps = 40;
    for (var i = 0; i < steps; i++) {
      final a = metric.length * i / steps;
      final b = metric.length * (i + 1) / steps;
      final t = i / steps;
      canvas.drawPath(
        metric.extractPath(a, b + 0.5),
        ribbon..strokeWidth = (0.07 - 0.055 * t) * s,
      );
    }

    // A second, thinner wisp of steam beside it.
    final wisp = Path()
      ..moveTo(0.66 * s, 0.4 * s)
      ..cubicTo(0.74 * s, 0.32 * s, 0.66 * s, 0.24 * s, 0.74 * s, 0.14 * s);
    canvas.drawPath(
      wisp,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 0.03 * s,
    );
  }

  @override
  bool shouldRepaint(_LogoPainter old) => old.color != color;
}
