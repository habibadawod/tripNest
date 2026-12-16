import 'package:flutter/material.dart';

// Lab 8 Task 1.1 - a ChangeNotifier: data + method + notifyListeners()
class ThemeController extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.light;

  ThemeMode get mode => _mode;

  void toggle() {
    _mode = _mode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners(); // "I changed": watchers rebuild
  }
}
