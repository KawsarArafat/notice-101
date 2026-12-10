import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'locale_config.dart';

class LocaleSwitcher extends StatelessWidget {
  const LocaleSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<Locale>(
      tooltip: context.tr('language.change'),
      icon: const Icon(Icons.language),
      onSelected: (locale) => context.setLocale(locale),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: AppLocales.english,
          child: Text(context.tr('language.english')),
        ),
        PopupMenuItem(
          value: AppLocales.bangla,
          child: Text(context.tr('language.bangla')),
        ),
      ],
    );
  }
}
