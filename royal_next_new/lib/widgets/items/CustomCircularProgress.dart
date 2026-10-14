import 'package:flutter/material.dart';

class CustomCircularProgressIndicator extends StatelessWidget {
  final double strokeWidth;
  final color1;
  final color2;
  final Widget logo;

  const CustomCircularProgressIndicator({
    Key? key,
    this.strokeWidth = 4.0,
    this.color1 = Colors.blue,
    this.color2 = Colors.red,
    required this.logo,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 50.0, // Adjust size as needed
          height: 50.0, // Adjust size as needed
          child: logo,
        ),
        SizedBox(
          width: 50.0, // Adjust size as needed
          height: 50.0, // Adjust size as needed
          child: CircularProgressIndicator(
            strokeWidth: strokeWidth,
            valueColor: AlwaysStoppedAnimation<Color>(color1),
            backgroundColor: color2,
          ),
        ),
      ],
    );
  }
}
