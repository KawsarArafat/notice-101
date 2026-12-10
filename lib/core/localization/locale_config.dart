import 'package:flutter/material.dart';

abstract final class AppLocales {
  static const english = Locale('en', 'US');
  static const bangla = Locale('bn', 'BD');

  static const supported = [english, bangla];
  static const fallback = english;
  static const translationsPath = 'assets/translations';
}
