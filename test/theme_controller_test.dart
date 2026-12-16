import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wanderly/state/theme_controller.dart';

// Lab 8 Task 3 - unit tests (Arrange, Act, Assert)
void main() {
  group('ThemeController', () {
    test('starts in light mode', () {
      final controller = ThemeController();
      expect(controller.mode, ThemeMode.light);
    });

    test('one toggle gives dark mode', () {
      final controller = ThemeController(); // Arrange
      controller.toggle(); // Act
      expect(controller.mode, ThemeMode.dark); // Assert
    });

    test('two toggles give light mode again', () {
      final controller = ThemeController();
      controller.toggle();
      controller.toggle();
      expect(controller.mode, ThemeMode.light);
    });

    test('toggle notifies its listeners', () {
      final controller = ThemeController();
      var calls = 0;
      controller.addListener(() => calls++);
      controller.toggle();
      expect(calls, 1);
    });
  });
}
