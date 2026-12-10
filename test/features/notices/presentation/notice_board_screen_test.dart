import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/app.dart';
import 'package:notice_101/core/localization/locale_config.dart';
import 'package:notice_101/core/providers/notice_providers.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';
import 'package:notice_101/features/notices/presentation/providers/notice_list_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    for (final locale in AppLocales.supported) {
      final suffix = locale.languageCode == 'en' ? 'en-US' : 'bn-BD';
      final json = await File(
        'assets/translations/$suffix.json',
      ).readAsString();
      testTranslations[locale.languageCode] = Map<String, dynamic>.from(
        jsonDecode(json) as Map,
      );
    }
  });

  testWidgets('renders the notice board and its main controls', (tester) async {
    await pumpNoticeBoard(tester, FakeNoticeRepository(sampleNotices));

    expect(find.text('Notice 101'), findsOneWidget);
    expect(find.text('Notices'), findsOneWidget);
    expect(find.byKey(const ValueKey('filter-all')), findsOneWidget);
    expect(find.byKey(const ValueKey('filter-unread')), findsOneWidget);
    expect(find.byKey(const ValueKey('mark-all-read')), findsOneWidget);
    expect(find.byKey(const ValueKey('notice-card-n_001')), findsOneWidget);
  });

  testWidgets('switches between All and Unread notices', (tester) async {
    await pumpNoticeBoard(tester, FakeNoticeRepository(sampleNotices));

    await tester.tap(find.byKey(const ValueKey('filter-unread')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('notice-card-n_001')), findsOneWidget);
    expect(find.byKey(const ValueKey('notice-card-n_002')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('filter-all')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('notice-card-n_002')), findsOneWidget);
  });

  testWidgets('shows the unread count for the whole notice list', (
    tester,
  ) async {
    await pumpNoticeBoard(tester, FakeNoticeRepository(sampleNotices));

    expect(find.text('2'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('filter-unread')));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('expands and collapses a notice in place', (tester) async {
    await pumpNoticeBoard(tester, FakeNoticeRepository(sampleNotices));
    final card = find.byKey(const ValueKey('notice-card-n_001'));

    expect(find.text('Body n_001'), findsNothing);
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(find.text('Body n_001'), findsOneWidget);

    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(find.text('Body n_001'), findsNothing);
  });

  testWidgets('opening an unread notice updates its indicator and count', (
    tester,
  ) async {
    final repository = FakeNoticeRepository(sampleNotices);
    await pumpNoticeBoard(tester, repository);

    await tester.tap(find.byKey(const ValueKey('notice-card-n_001')));
    await tester.pumpAndSettle();

    expect(repository.readCalls, 1);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('New'), findsOneWidget);
    expect(find.text('Read'), findsAtLeastNWidgets(1));
  });

  testWidgets('Mark all read updates notices and hides its action', (
    tester,
  ) async {
    final repository = FakeNoticeRepository(sampleNotices);
    await pumpNoticeBoard(tester, repository);

    await tester.tap(find.byKey(const ValueKey('mark-all-read')));
    await tester.pumpAndSettle();

    expect(repository.markAllCalls, 1);
    expect(find.text('All notices marked as read.'), findsOneWidget);
    expect(find.byKey(const ValueKey('mark-all-read')), findsNothing);
  });

  testWidgets('Unread with no unread notices shows the caught-up message', (
    tester,
  ) async {
    final allRead = sampleNotices
        .map((notice) => notice.copyWith(isRead: true))
        .toList();
    await pumpNoticeBoard(tester, FakeNoticeRepository(allRead));

    await tester.tap(find.byKey(const ValueKey('filter-unread')));
    await tester.pumpAndSettle();

    expect(find.text("You're all caught up"), findsOneWidget);
    expect(find.text('You have no unread notices.'), findsOneWidget);
  });

  testWidgets('shows card-shaped skeletons during initial loading', (
    tester,
  ) async {
    final repository = FakeNoticeRepository(sampleNotices);
    final fetchGate = Completer<void>();
    repository.fetchGate = fetchGate;
    await pumpNoticeBoard(tester, repository, settle: false);
    await tester.pump();

    expect(
      find.byKey(const ValueKey('notice-loading-skeleton')),
      findsOneWidget,
    );
    expect(find.byType(Card), findsAtLeastNWidgets(1));

    fetchGate.complete();
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('notice-loading-skeleton')), findsNothing);
  });

  testWidgets('fetch error offers Retry and recovers', (tester) async {
    final repository = FakeNoticeRepository(sampleNotices)..fetchFailures = 1;
    await pumpNoticeBoard(tester, repository);

    expect(find.text("Couldn't load notices"), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(repository.fetchCalls, 2);
    expect(find.byKey(const ValueKey('notice-card-n_001')), findsOneWidget);
  });

  testWidgets('save failure shows a friendly snackbar with Retry', (
    tester,
  ) async {
    final repository = FakeNoticeRepository(sampleNotices)..readFailures = 1;
    await pumpNoticeBoard(tester, repository);

    await tester.tap(find.byKey(const ValueKey('notice-card-n_001')));
    await tester.pumpAndSettle();
    expect(find.text("Couldn't save this notice."), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(repository.readCalls, 2);
    expect(find.text('Notice marked as read.'), findsOneWidget);
  });

  testWidgets('switches notice and interface labels to Bangla', (tester) async {
    await pumpNoticeBoard(tester, FakeNoticeRepository(sampleNotices));

    await tester.tap(find.byTooltip('Change language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bangla'));
    await tester.pumpAndSettle();

    expect(find.text('\u09a8\u09cb\u099f\u09bf\u09b6'), findsOneWidget);
    expect(
      find.text('\u09b6\u09bf\u09b0\u09cb\u09a8\u09be\u09ae n_001'),
      findsOneWidget,
    );
    expect(
      find.text(
        '\u09b8\u09ac \u09a8\u09cb\u099f\u09bf\u09b6 \u09aa\u09a1\u09bc\u09be \u09b9\u09bf\u09b8\u09c7\u09ac\u09c7 \u099a\u09bf\u09b9\u09cd\u09a8\u09bf\u09a4 \u0995\u09b0\u09c1\u09a8',
      ),
      findsOneWidget,
    );
  });

  testWidgets('supports intentional light and dark theme rendering', (
    tester,
  ) async {
    await pumpNoticeBoard(tester, FakeNoticeRepository(sampleNotices));
    var app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.brightness, Brightness.light);
    expect(app.darkTheme?.brightness, Brightness.dark);

    await tester.tap(find.byTooltip('Change theme'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });
}

Future<void> pumpNoticeBoard(
  WidgetTester tester,
  FakeNoticeRepository repository, {
  bool settle = true,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        noticeRepositoryProvider.overrideWith((ref) async => repository),
      ],
      child: EasyLocalization(
        supportedLocales: AppLocales.supported,
        fallbackLocale: AppLocales.fallback,
        path: AppLocales.translationsPath,
        startLocale: AppLocales.english,
        saveLocale: false,
        assetLoader: _TestTranslationLoader(testTranslations),
        child: const Notice101App(),
      ),
    ),
  );
  if (settle) {
    final appElement = tester.element(find.byType(Notice101App));
    await ProviderScope.containerOf(
      appElement,
      listen: false,
    ).read(noticeListControllerProvider.future);
    await tester.pumpAndSettle();
  }
}

final sampleNotices = [
  notice('n_001', isRead: false),
  notice('n_002', isRead: true),
  notice('n_003', isRead: false),
];

Notice notice(String id, {required bool isRead}) => Notice(
  id: id,
  category: id == 'n_003' ? 'exams' : 'classes',
  titleEn: 'Title $id',
  titleBn: '\u09b6\u09bf\u09b0\u09cb\u09a8\u09be\u09ae $id',
  bodyEn: 'Body $id',
  bodyBn: '\u09ac\u09bf\u09ac\u09b0\u09a3 $id',
  publishedAt: '09:00:00',
  isRead: isRead,
);

class FakeNoticeRepository implements NoticeRepository {
  FakeNoticeRepository(List<Notice> notices) : notices = List.of(notices);

  List<Notice> notices;
  Completer<void>? fetchGate;
  int fetchFailures = 0;
  int readFailures = 0;
  int markAllFailures = 0;
  int fetchCalls = 0;
  int readCalls = 0;
  int markAllCalls = 0;

  @override
  Future<List<Notice>> fetchNotices({bool unreadOnly = false}) async {
    fetchCalls++;
    final gate = fetchGate;
    fetchGate = null;
    if (gate != null) await gate.future;
    if (fetchFailures > 0) {
      fetchFailures--;
      throw StateError('fetch failed');
    }
    return unreadOnly
        ? notices.where((notice) => !notice.isRead).toList(growable: false)
        : List.of(notices);
  }

  @override
  Future<void> markRead(String id) async {
    readCalls++;
    if (readFailures > 0) {
      readFailures--;
      throw StateError('save failed');
    }
    notices = notices
        .map(
          (notice) => notice.id == id ? notice.copyWith(isRead: true) : notice,
        )
        .toList(growable: false);
  }

  @override
  Future<int> markAllRead() async {
    markAllCalls++;
    if (markAllFailures > 0) {
      markAllFailures--;
      throw StateError('save all failed');
    }
    final updated = notices.where((notice) => !notice.isRead).length;
    notices = notices
        .map((notice) => notice.copyWith(isRead: true))
        .toList(growable: false);
    return updated;
  }
}

final Map<String, Map<String, dynamic>> testTranslations = {};

class _TestTranslationLoader extends AssetLoader {
  const _TestTranslationLoader(this.translations);

  final Map<String, Map<String, dynamic>> translations;

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async {
    return translations[locale.languageCode];
  }
}
