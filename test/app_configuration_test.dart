import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/app.dart';
import 'package:notice_101/core/localization/locale_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('language and theme menus update the app settings', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: EasyLocalization(
          supportedLocales: AppLocales.supported,
          fallbackLocale: AppLocales.fallback,
          path: AppLocales.translationsPath,
          startLocale: AppLocales.english,
          child: const Notice101App(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Notice 101'), findsOneWidget);

    await tester.tap(find.byTooltip('Change language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bangla'));
    await tester.pumpAndSettle();

    expect(find.text('নোটিশ ১০১'), findsOneWidget);

    await tester.tap(find.byTooltip('থিম পরিবর্তন করুন'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ডার্ক'));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });
}
