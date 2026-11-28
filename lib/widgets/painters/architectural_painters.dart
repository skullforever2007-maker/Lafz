import 'dart:math' as math;
import 'package:flutter/material.dart';

class LotusFlowerPainter extends CustomPainter {
  final double opacity;

  LotusFlowerPainter({this.opacity = 0.85});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width * 0.48;
    final innerRadius = size.width * 0.36;

    final backPetalPaint = Paint()
      ..color = const Color(0xFF9FB89E).withOpacity(opacity * 0.75)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 12; i++) {
      final angle = (i * 2 * math.pi / 12) + (math.pi / 12);
      _drawPetal(
        canvas,
        center,
        outerRadius,
        size.width * 0.14,
        angle,
        backPetalPaint,
      );
    }

    final frontPetalPaint = Paint()
      ..color = const Color(0xFFEAE7DA).withOpacity(opacity)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 12; i++) {
      final angle = i * 2 * math.pi / 12;
      _drawPetal(
        canvas,
        center,
        innerRadius,
        size.width * 0.13,
        angle,
        frontPetalPaint,
      );
    }

    final centerPaint = Paint()
      ..color = const Color(0xFFD8BA48).withOpacity(opacity)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, size.width * 0.08, centerPaint);
  }

  void _drawPetal(
      Canvas canvas,
      Offset center,
      double length,
      double width,
      double angle,
      Paint paint,
      ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    final path = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(width, length * 0.55, 0, length)
      ..quadraticBezierTo(-width, length * 0.55, 0, 0)
      ..close();

    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MosqueSilhouettePainter extends CustomPainter {
  final Color color;

  MosqueSilhouettePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    final base = size.height;

    final m1X = size.width * 0.25;
    path.addRect(Rect.fromLTWH(m1X, base * 0.25, 10, base * 0.75));
    path.addOval(
      Rect.fromCircle(center: Offset(m1X + 5, base * 0.24), radius: 6),
    );
    path.addRect(Rect.fromLTWH(m1X + 4, base * 0.12, 2, base * 0.12));

    final domeCenterX = size.width * 0.58;
    final domeBaseY = base * 0.58;
    final domePath = Path()
      ..moveTo(domeCenterX - 38, domeBaseY)
      ..cubicTo(
        domeCenterX - 42,
        domeBaseY - 35,
        domeCenterX - 10,
        domeBaseY - 48,
        domeCenterX,
        domeBaseY - 62,
      )
      ..cubicTo(
        domeCenterX + 10,
        domeBaseY - 48,
        domeCenterX + 42,
        domeBaseY - 35,
        domeCenterX + 38,
        domeBaseY,
      )
      ..close();
    path.addPath(domePath, Offset.zero);
    path.addRect(Rect.fromLTWH(domeCenterX - 1.2, domeBaseY - 76, 2.4, 16));
    path.addRect(
      Rect.fromLTWH(domeCenterX - 42, domeBaseY, 84, base - domeBaseY),
    );

    final m2X = size.width * 0.86;
    path.addRect(Rect.fromLTWH(m2X, base * 0.22, 11, base * 0.78));
    path.addOval(
      Rect.fromCircle(center: Offset(m2X + 5.5, base * 0.21), radius: 6.5),
    );
    path.addRect(Rect.fromLTWH(m2X + 4.5, base * 0.08, 2, base * 0.13));

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class BackgroundWatermarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFE3DEC9).withOpacity(0.55)
      ..style = PaintingStyle.fill;

    canvas.drawRect(
      Rect.fromLTWH(28, size.height - 220, 14, 220),
      paint,
    );
    canvas.drawCircle(Offset(35, size.height - 224), 8, paint);

    canvas.drawRect(
      Rect.fromLTWH(size.width - 44, size.height - 250, 16, 250),
      paint,
    );
    canvas.drawCircle(Offset(size.width - 36, size.height - 255), 9, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}