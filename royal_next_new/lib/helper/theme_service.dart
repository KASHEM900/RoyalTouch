import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class ThemeService {
  final _getStorage = GetStorage();
  final themeKey = "isDarkMode";

  ThemeMode getThemeMode() {
    return isDarkModeEnabled() ? ThemeMode.dark : ThemeMode.light;
  }

  bool isDarkModeEnabled() {
    return _getStorage.read(themeKey) ?? false;
  }

  void saveThemeMode(bool isDarkMode) {
    _getStorage.write(themeKey, isDarkMode);
  }

  void changeThemeMode() {
    Get.changeThemeMode(isDarkModeEnabled() ? ThemeMode.light : ThemeMode.dark);
    saveThemeMode(!isDarkModeEnabled());
  }
}
