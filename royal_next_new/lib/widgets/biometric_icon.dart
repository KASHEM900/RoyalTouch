import 'package:flutter/material.dart';

class BiometricIcon extends StatelessWidget {
  final double size;
  final Color color;

  const BiometricIcon({
    Key? key,
    this.size = 36.0,
    required this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Fingerprint icon as the base
        Icon(
          Icons.fingerprint,
          size: size,
          color: color,
        ),
        // Face icon slightly offset to the right and smaller
        Positioned(
          right: 0,
          top: 0,
          child: Icon(
            Icons.face,
            size: size * 0.6,
            color: color,
          ),
        ),
      ],
    );
  }
}
