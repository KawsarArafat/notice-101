import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class ThemeModeSwitcher extends StatelessWidget {
  const ThemeModeSwitcher({
    required this.themeMode,
    required this.onChanged,
    super.key,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<ThemeMode>(
      tooltip: context.tr('theme.change'),
      icon: const Icon(Icons.brightness_6_outlined),
      initialValue: themeMode,
      onSelected: onChanged,
      itemBuilder: (context) => [
        PopupMenuItem(
          value: ThemeMode.system,
          child: Text(context.tr('theme.system')),
        ),
        PopupMenuItem(
          value: ThemeMode.light,
          child: Text(context.tr('theme.light')),
        ),
        PopupMenuItem(
          value: ThemeMode.dark,
          child: Text(context.tr('theme.dark')),
        ),
      ],
    );
  }
}
