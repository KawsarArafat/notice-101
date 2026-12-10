import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'core/localization/locale_switcher.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_mode_switcher.dart';
import 'features/notices/presentation/screens/notice_board_screen.dart';

class Notice101App extends StatefulWidget {
  const Notice101App({super.key});

  @override
  State<Notice101App> createState() => _Notice101AppState();
}

class _Notice101AppState extends State<Notice101App> {
  ThemeMode _themeMode = ThemeMode.system;

  void _setThemeMode(ThemeMode themeMode) {
    setState(() => _themeMode = themeMode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => 'app.title'.tr(),
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: context.localizationDelegates,
      home: _AppHomeScreen(
        themeMode: _themeMode,
        onThemeModeChanged: _setThemeMode,
      ),
    );
  }
}

class _AppHomeScreen extends StatelessWidget {
  const _AppHomeScreen({
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('app.title')),
        actions: [
          const LocaleSwitcher(),
          ThemeModeSwitcher(
            themeMode: themeMode,
            onChanged: onThemeModeChanged,
          ),
        ],
      ),
      body: const NoticeBoardScreen(),
    );
  }
}
