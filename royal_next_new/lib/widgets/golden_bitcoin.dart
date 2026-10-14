import 'package:flutter/material.dart';
import 'package:royal_next_app/utils/color_utils.dart';

class GoldenBitcoin extends StatelessWidget {
  final double size;
  const GoldenBitcoin({
    super.key,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.amber,
            width: 2,
          ),
          color: Colors.amber,
          boxShadow: [
            BoxShadow(
              color: Colors.white.withOpacity(0.2),
              blurRadius: 15,
              spreadRadius: 15,
              offset: const Offset(0, 0),
            ),
          ]),
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Icon(
          Icons.currency_bitcoin,
          size: size * MediaQuery.of(context).size.height / 925,
          color: Colors.amber.lighten(40),
        ),
      ),
    );
  }
}
