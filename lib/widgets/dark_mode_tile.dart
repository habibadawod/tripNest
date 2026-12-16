import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/theme_controller.dart';

// Lab 8 Task 1.5 - its own widget so Task 4 can test it alone
class DarkModeTile extends StatelessWidget {
  const DarkModeTile({super.key});

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: const Text('Dark mode'),
      value: context.watch<ThemeController>().mode == ThemeMode.dark,
      onChanged: (_) => context.read<ThemeController>().toggle(),
    );
  }
}
