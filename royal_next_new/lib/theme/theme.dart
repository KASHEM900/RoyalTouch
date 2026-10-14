import 'package:flutter/material.dart';
import 'package:royal_next_app/utils/color_utils.dart';

ColorScheme getColorScheme(bool light) {
  return light
      ? ColorScheme(
          brightness: Brightness.light,
          primary: Colors.teal,
          onPrimary: Colors.white,
          secondary: Colors.white,
          onSecondary: Colors.black,
          error: Colors.red,
          onError: Colors.white,
          background: Colors.grey[200]!,
          onBackground: Colors.grey.shade900,
          surface: Colors.black,
          onSurface: Colors.grey.shade800,
          surfaceTint: Colors.transparent)
      : ColorScheme(
          brightness: Brightness.dark,
          primary: Colors.teal,
          onPrimary: Colors.white,
          secondary: calculateShade(Colors.black, 580),
          onSecondary: Colors.grey.shade300,
          error: Colors.red,
          onError: Colors.white,
          background: Colors.grey.shade900,
          onBackground: Colors.grey.shade400,
          surface: Colors.white,
          onSurface: Colors.grey.shade300,
          surfaceTint: Colors.transparent);
}

BottomNavigationBarThemeData getBottomNavBarTheme(bool light) {
  return light
      ? BottomNavigationBarThemeData(
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          backgroundColor: Colors.white,
          selectedIconTheme: IconThemeData(color: Colors.grey.shade900),
          unselectedIconTheme: IconThemeData(color: Colors.grey.shade900),
          selectedLabelStyle: TextStyle(color: Colors.grey.shade900))
      : BottomNavigationBarThemeData(
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          backgroundColor: calculateShade(Colors.black, 580),
          selectedIconTheme: const IconThemeData(color: Colors.white),
          unselectedIconTheme: const IconThemeData(color: Colors.white),
          selectedLabelStyle: const TextStyle(color: Colors.white));
}
