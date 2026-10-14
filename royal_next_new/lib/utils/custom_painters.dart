import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:royal_next_app/utils/color_utils.dart';

class BlurPainter extends CustomPainter {
  final Color color;
  final Alignment alignment;
  final double opacity;

  BlurPainter({
    required this.color,
    required this.alignment,
    this.opacity = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Create a rect to define the area to be blurred
    Rect rect = Offset.zero & size;
    Paint paint = Paint();
    paint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 100);
    paint.color = color;

    Offset offset = Offset.zero;
    switch (alignment) {
      case Alignment.topLeft:
        offset = Offset.zero;
        break;
      case Alignment.topRight:
        offset = Offset(rect.width, 0);
        break;
      case Alignment.bottomLeft:
        offset = Offset(0, rect.height);
        break;
      case Alignment.bottomRight:
        offset = Offset(rect.width, rect.height);
        break;
      case Alignment.topCenter:
        offset = Offset(rect.width / 2, 0);
        break;
      case Alignment.bottomCenter:
        offset = Offset(rect.width / 2, rect.height);
        break;
      default:
        offset = Offset.zero;
        break;
    }

    // Draw directly without saveLayer to avoid opacity issues
    canvas.drawCircle(offset, size.width / 2, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

class NoneBlurPainter extends CustomPainter {
  final Color color;
  final Alignment alignment;
  final double opacity;

  NoneBlurPainter({
    required this.color,
    required this.alignment,
    this.opacity = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Create a rect to define the area to be blurred
    Rect rect = Offset.zero & size;
    Paint paint = Paint();
    paint.shader = RadialGradient(colors: [
      calculateShade(color, 100),
      calculateShade(color, 200),
      calculateShade(color, 600)
    ]).createShader(rect);

    Offset offset = Offset.zero;
    switch (alignment) {
      case Alignment.topLeft:
        offset = Offset.zero;
        break;
      case Alignment.topRight:
        offset = Offset(rect.width, 0);
        break;
      case Alignment.bottomLeft:
        offset = Offset(0, rect.height);
        break;
      case Alignment.bottomRight:
        offset = Offset(rect.width, rect.height);
        break;
      case Alignment.topCenter:
        offset = Offset(rect.width / 2, 0);
        break;
      case Alignment.bottomCenter:
        offset = Offset(rect.width / 2, rect.height);
        break;
      default:
        offset = Offset.zero;
        break;
    }

    // Draw directly without saveLayer to avoid opacity issues
    canvas.drawCircle(offset, size.width / 2, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
