import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

String getGreeting() {
  final hour = DateTime.now().hour;

  if (hour < 12) {
    return 'Good Morning';
  } else if (hour < 17) {
    return 'Good Afternoon';
  }
  return 'Good Evening';
}

String add_commas_2_fixed(double number) {
  var f = NumberFormat("###,###,###,##0.00", "en_US");
  return f.format(number);
}

String add_commas_1_fixed(double number) {
  var f = NumberFormat("###,###,###,##0.0", "en_US");
  return f.format(number);
}

String add_commas(double number) {
  var f = NumberFormat("###,###,###,##0.##", "en_US");
  return f.format(number);
}

class FittedText extends StatelessWidget {
  final Text child;
  const FittedText({required this.child});

  @override
  Widget build(BuildContext context) {
    double factor = MediaQuery.of(context).size.height / 925;
    TextStyle fitted = child.style ?? TextStyle();
    return Text(
      child.data!,
      style: fitted.copyWith(fontSize: (fitted.fontSize ?? 14) * factor),
      maxLines: child.maxLines,
      overflow: child.overflow,
    );
  }
}

class FittedRichText extends StatelessWidget {
  final RichText child;

  FittedRichText({required this.child});

  @override
  Widget build(BuildContext context) {
    double factor = MediaQuery.of(context).size.height / 925;
    return RichText(
      text: child.text,
      textDirection: child.textDirection,
      textAlign: child.textAlign,
      softWrap: child.softWrap,
      overflow: child.overflow,
      textScaler: TextScaler.linear(factor),
      maxLines: child.maxLines,
    );
  }
}
