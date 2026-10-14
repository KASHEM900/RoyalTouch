import 'package:flutter/material.dart';
import 'package:royal_next_app/utils/custom_painters.dart';

class BGAnimatedNotBlured extends StatelessWidget {
  final Color background;
  final Alignment alignment;

  const BGAnimatedNotBlured(
      {super.key, required this.background, required this.alignment});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SizedBox.expand(
        child: CustomPaint(
          painter: NoneBlurPainter(
            color: Colors.teal,
            alignment: alignment,
            opacity: 1.0,
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}
