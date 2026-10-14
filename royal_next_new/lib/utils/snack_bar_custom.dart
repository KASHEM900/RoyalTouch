import 'package:flutter/material.dart';

//Singleton class
class SnackBarCustom {
  static final SnackBarCustom _instance = SnackBarCustom._internal();

  factory SnackBarCustom() {
    return _instance;
  }

  SnackBarCustom._internal();

  showSnackBar(BuildContext context, String title) {
    final snackBar = SnackBar(
      duration: const Duration(milliseconds: 1000),
      behavior: SnackBarBehavior.floating,
      elevation: 6.0,
      content: Text(title),
    );
    // final snackBar = SnackBar(content: Text('Your SnackBar Message'));
    ScaffoldMessenger.of(context).showSnackBar(snackBar);

    // Scaffold.of(context).showSnackBar(snackBar);
  }
}
