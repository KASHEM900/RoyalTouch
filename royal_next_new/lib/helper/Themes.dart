import 'package:flutter/material.dart';
import 'package:royal_next_app/constants/app_constants.dart';
import 'package:royal_next_app/helper/CustomColors.dart';

class Themes {
  final lightTheme = ThemeData.light().copyWith(
    primaryColor: CustomColors.PrimaryColor,
    primaryColorDark: CustomColors.PrimaryColor,
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(
      //brightness: Brightness.light,
      color: CustomColors.PrimaryColor,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: CustomColors.PrimaryColor,
    ),
    shadowColor: Colors.grey.withOpacity(0.5),
    visualDensity: VisualDensity.adaptivePlatformDensity,
    canvasColor: Colors.grey[100],
    cardTheme: const CardTheme(
      color: Colors.white,
      elevation: AppConstants.CARD_ELEVATION,
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(),
      bodyMedium: TextStyle(),
      titleMedium: TextStyle(),
    ).apply(
      bodyColor: Colors.black,
      displayColor: Colors.black,
    ),
    iconTheme: const IconThemeData(
      color: CustomColors.PrimaryColor,
    ),
    tabBarTheme: TabBarTheme(
        unselectedLabelColor: Colors.grey.shade400,
        labelColor: Colors.white,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: const BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: Colors.white,
              width: 4.0,
            ),
          ),
        )),
    dataTableTheme: const DataTableThemeData(
        headingTextStyle: TextStyle(color: Colors.blueAccent)),
    colorScheme:
        ColorScheme.fromSwatch().copyWith(secondary: Colors.blueAccent),
  );

  final darkTheme = ThemeData.dark().copyWith(
      primaryColor: CustomColors.PrimaryColorDark,
      primaryColorDark: CustomColors.PrimaryColorDark,
      scaffoldBackgroundColor: CustomColors.BackgroundColorDark,
      //Colors.grey[600],
      appBarTheme: const AppBarTheme(
        //brightness: Brightness.dark,
        color: CustomColors.PrimaryColorDark,
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: CustomColors.PrimaryColorDark,
      ),
      visualDensity: VisualDensity.adaptivePlatformDensity,
      cardTheme: const CardTheme(
        color: CustomColors.AccentColorDark, //Colors.grey[600],
        elevation: AppConstants.CARD_ELEVATION,
      ),
      shadowColor: Colors.grey.withOpacity(0.5),
      canvasColor: CustomColors.BackgroundColorDark,
      //Colors.grey[800],
      primaryIconTheme: const IconThemeData(color: CustomColors.PrimaryColor),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(),
        bodyMedium: TextStyle(),
        titleMedium: TextStyle(),
      ).apply(
        bodyColor: Colors.white,
        displayColor: Colors.white,
      ),
      tabBarTheme: const TabBarTheme(
          unselectedLabelColor: Colors.white,
          labelColor: CustomColors.AccentColorDark,
          indicatorSize: TabBarIndicatorSize.tab,
          indicator: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: CustomColors.AccentColorDark,
                width: 2.0,
              ),
            ),
          )),
      iconTheme: const IconThemeData(
        color: Colors.white,
      ),
      colorScheme:
          ColorScheme.fromSwatch().copyWith(secondary: Colors.pinkAccent));
}
