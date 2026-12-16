import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:wanderly/state/theme_controller.dart';
import 'package:wanderly/widgets/dark_mode_tile.dart';

// Lab 8 Task 4 - widget test: pumpWidget, find, tap, pump, expect
void main() {
  testWidgets('Dark mode switch toggles the theme', (tester) async {
    // Arrange
    final controller = ThemeController();
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: controller,
      child: const MaterialApp(home: Scaffold(body: DarkModeTile())),
    ));
    expect(find.text('Dark mode'), findsOneWidget);

    // Act
    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();

    // Assert
    expect(controller.mode, ThemeMode.dark);
    final tile = tester.widget<SwitchListTile>(find.byType(SwitchListTile));
    expect(tile.value, isTrue);
  });

  testWidgets('tapping twice goes back to light', (tester) async {
    final controller = ThemeController();
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: controller,
      child: const MaterialApp(home: Scaffold(body: DarkModeTile())),
    ));

    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();
    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();

    expect(controller.mode, ThemeMode.light);
    final tile = tester.widget<SwitchListTile>(find.byType(SwitchListTile));
    expect(tile.value, isFalse);
  });
}
