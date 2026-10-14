import 'package:flutter/material.dart';
import 'package:royal_next_app/utils/custom_painters.dart';

class BGAnimatedBlurred extends StatelessWidget {
  final Color background;
  final Alignment alignment;
  const BGAnimatedBlurred(
      {super.key, required this.background, required this.alignment});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: background,
      body: SizedBox.expand(
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: BlurPainter(
                color: Colors.teal,
                alignment: alignment,
                opacity: 1.0,
              ),
              size: Size.infinite,
            ),
            // Use a colored overlay with surface color instead of withOpacity
            ColoredBox(
              color: Theme.of(context)
                  .colorScheme
                  .surface
                  .withAlpha(102), // 0.4 opacity equivalent
            ),
          ],
        ),
      ),
    );
  }
}
