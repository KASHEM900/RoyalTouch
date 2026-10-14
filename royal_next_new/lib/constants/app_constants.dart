import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';

class AppConstants {
  static const registrationTitle = "Registration";
  static const resetPasswordTitle = "Reset Password";
  static const changePasswordTitle = "Change Password";

  static const double CARD_ELEVATION = 2;

  static errorSnackBar({required String msg}) {
    return Get.snackbar('Error', '$msg',
        duration: const Duration(seconds: 5),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red[400],
        colorText: Colors.white);
  }

  static String formattedDate(String date) {
    // Handle null or empty date strings
    if (date.isEmpty || date.trim().isEmpty) {
      return 'N/A';
    }

    try {
      String formatString = date.replaceAll(RegExp('\\s+'), ' ');
      var inputDateFormat = DateFormat('MMM d yyyy h:mma');
      var inputDate = inputDateFormat.parse(formatString);

      var outputDateFormat = DateFormat('d MMM yyyy');
      //var outputDateFormat = DateFormat('MMM/dd/yyyy');
      var outputDate = outputDateFormat.format(inputDate);

      return outputDate;
    } catch (e) {
      // Return the original date string if parsing fails
      return date.isNotEmpty ? date : 'N/A';
    }
  }

  static String formattedDateReport(String date) {
    var inputDateFormat = DateFormat('M/d/yyyy h:mm:hh a');
    var inputDate = inputDateFormat.parse(date);

    var outputDateFormat = DateFormat('d MMM yyyy');
    var outputDate = outputDateFormat.format(inputDate);

    return outputDate;
  }

  static double roundDown(double value, int precision) {
    final isNegative = value.isNegative;
    final mod = pow(10.0, precision);
    final roundDown = (((value.abs() * mod).floor()) / mod);
    return isNegative ? -roundDown : roundDown;
  }

  static GetStorage sharedPreference = GetStorage();
}
