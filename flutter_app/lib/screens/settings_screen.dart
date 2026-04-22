import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  final bool useCelsius;
  final VoidCallback onUnitToggle;
  final bool themeValue;
  final void Function(bool) onThemeToggle;

  const SettingsScreen({
    super.key,
    required this.useCelsius,
    required this.onUnitToggle,
    required this.themeValue,
    required this.onThemeToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Column(
        children: [
          SwitchListTile(
            title: const Text('Use Celsius'),
            value: useCelsius,
            onChanged: (_) => onUnitToggle(),
          ),
          SwitchListTile(
            title: const Text('Dark Mode'),
            value: themeValue,
            onChanged: (v) => onThemeToggle(v),
          ),
        ],
      ),
    );
  }
}
