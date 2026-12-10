import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/providers/notice_providers.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';
import 'package:notice_101/features/notices/presentation/providers/notice_list_controller.dart';
import 'package:notice_101/features/notices/presentation/providers/notice_list_state.dart';

void main() {
  test('shows the loading state while the first fetch is pending', () async {
    final repository = FakeNoticeRepository(sampleNotices);
    repository.fetchGate = Completer<void>();
    final container = createContainer(repository);
    addTearDown(container.dispose);
    final subscription = container.listen(
      noticeListControllerProvider,
      (previous, next) {},
      fireImmediately: true,
    );
    addTearDown(subscription.close);

    expect(container.read(noticeListControllerProvider).isLoading, isTrue);

    repository.fetchGate!.complete();
    final loaded = await container.read(noticeListControllerProvider.future);

    expect(loaded.notices, hasLength(3));
    expect(loaded.unreadCount, 2);
  });

  test('switches All and Unread views without losing notice state', () async {
    final repository = FakeNoticeRepository(sampleNotices);
    final container = createContainer(repository);
    addTearDown(container.dispose);
    await loadController(container);
    final controller = container.read(noticeListControllerProvider.notifier);

    controller.setFilter(NoticeFilter.unread);
    expect(stateOf(container).visibleNotices.map((notice) => notice.id), [
      'n_001',
      'n_003',
    ]);
    expect(stateOf(container).unreadCount, 2);

    controller.setFilter(NoticeFilter.all);
    expect(stateOf(container).visibleNotices, hasLength(3));
    expect(stateOf(container).unreadCount, 2);
  });

  test(
    'marks an unread notice read optimistically before save completes',
    () async {
      final repository = FakeNoticeRepository(sampleNotices);
      final readGate = Completer<void>();
      repository.readGate = readGate;
      final container = createContainer(repository);
      addTearDown(container.dispose);
      await loadController(container);
      final controller = container.read(noticeListControllerProvider.notifier);

      final operation = controller.markNoticeRead('n_001');
      expect(stateOf(container).notices.first.isRead, isTrue);
      expect(stateOf(container).unreadCount, 1);
      expect(stateOf(container).savingNoticeId, 'n_001');

      readGate.complete();
      expect(await operation, NoticeOperationResult.succeeded);
      expect(stateOf(container).notices.first.isRead, isTrue);
      expect(stateOf(container).isSaving, isFalse);
    },
  );

  test('rolls an individual read back when saving fails', () async {
    final repository = FakeNoticeRepository(sampleNotices)..failNextRead = true;
    final container = createContainer(repository);
    addTearDown(container.dispose);
    await loadController(container);
    final controller = container.read(noticeListControllerProvider.notifier);
    controller.setFilter(NoticeFilter.unread);

    final operation = controller.markNoticeRead('n_001');
    expect(stateOf(container).unreadCount, 1);
    expect(stateOf(container).visibleNotices, hasLength(1));

    expect(await operation, NoticeOperationResult.failed);
    expect(stateOf(container).unreadCount, 2);
    expect(stateOf(container).visibleNotices.map((notice) => notice.id), [
      'n_001',
      'n_003',
    ]);
    expect(stateOf(container).failedOperation?.noticeId, 'n_001');
  });

  test('marks all notices read optimistically before save completes', () async {
    final repository = FakeNoticeRepository(sampleNotices);
    repository.markAllGate = Completer<void>();
    final container = createContainer(repository);
    addTearDown(container.dispose);
    await loadController(container);
    final controller = container.read(noticeListControllerProvider.notifier);

    final operation = controller.markAllRead();
    expect(stateOf(container).unreadCount, 0);
    expect(stateOf(container).notices.every((notice) => notice.isRead), isTrue);
    expect(stateOf(container).isMarkAllReadPending, isTrue);

    repository.markAllGate!.complete();
    expect(await operation, NoticeOperationResult.succeeded);
    expect(stateOf(container).isMarkAllReadPending, isFalse);
  });

  test('restores the exact notice collection after mark-all failure', () async {
    final repository = FakeNoticeRepository(sampleNotices)
      ..failNextMarkAll = true;
    final container = createContainer(repository);
    addTearDown(container.dispose);
    await loadController(container);
    final controller = container.read(noticeListControllerProvider.notifier);
    controller.setFilter(NoticeFilter.unread);

    final operation = controller.markAllRead();
    expect(stateOf(container).unreadCount, 0);

    expect(await operation, NoticeOperationResult.failed);
    expect(stateOf(container).unreadCount, 2);
    expect(stateOf(container).visibleNotices.map((notice) => notice.id), [
      'n_001',
      'n_003',
    ]);
    expect(stateOf(container).isMarkAllReadPending, isFalse);
    expect(
      stateOf(container).failedOperation?.kind,
      NoticeSaveKind.markAllRead,
    );
  });

  test('retries a failed individual save successfully', () async {
    final repository = FakeNoticeRepository(sampleNotices)..failNextRead = true;
    final container = createContainer(repository);
    addTearDown(container.dispose);
    await loadController(container);
    final controller = container.read(noticeListControllerProvider.notifier);

    expect(
      await controller.markNoticeRead('n_001'),
      NoticeOperationResult.failed,
    );
    expect(stateOf(container).notices.first.isRead, isFalse);

    expect(
      await controller.retryFailedOperation(),
      NoticeOperationResult.succeeded,
    );
    expect(stateOf(container).notices.first.isRead, isTrue);
    expect(stateOf(container).failedOperation, isNull);
    expect(repository.readCalls, 2);
  });

  test(
    'a failed retry keeps the rolled-back state and retry descriptor',
    () async {
      final repository = FakeNoticeRepository(sampleNotices)
        ..failNextRead = true;
      final container = createContainer(repository);
      addTearDown(container.dispose);
      await loadController(container);
      final controller = container.read(noticeListControllerProvider.notifier);

      await controller.markNoticeRead('n_001');
      repository.failNextRead = true;

      expect(
        await controller.retryFailedOperation(),
        NoticeOperationResult.failed,
      );
      expect(stateOf(container).notices.first.isRead, isFalse);
      expect(stateOf(container).unreadCount, 2);
      expect(stateOf(container).failedOperation?.noticeId, 'n_001');
    },
  );

  test(
    'prevents duplicate saves and rejects conflicting bulk operations',
    () async {
      final repository = FakeNoticeRepository(sampleNotices);
      final readGate = Completer<void>();
      repository.readGate = readGate;
      final container = createContainer(repository);
      addTearDown(container.dispose);
      await loadController(container);
      final controller = container.read(noticeListControllerProvider.notifier);

      final individual = controller.markNoticeRead('n_001');
      expect(
        await controller.markNoticeRead('n_001'),
        NoticeOperationResult.ignored,
      );
      expect(await controller.markAllRead(), NoticeOperationResult.ignored);
      expect(repository.readCalls, 1);
      expect(repository.markAllCalls, 0);

      readGate.complete();
      await individual;

      final markAllGate = Completer<void>();
      repository.markAllGate = markAllGate;
      final bulk = controller.markAllRead();
      expect(
        await controller.markNoticeRead('n_003'),
        NoticeOperationResult.ignored,
      );
      expect(repository.markAllCalls, 1);
      expect(repository.readCalls, 1);

      markAllGate.complete();
      await bulk;
    },
  );

  test('retries a failed mark-all save successfully', () async {
    final repository = FakeNoticeRepository(sampleNotices)
      ..failNextMarkAll = true;
    final container = createContainer(repository);
    addTearDown(container.dispose);
    await loadController(container);
    final controller = container.read(noticeListControllerProvider.notifier);

    expect(await controller.markAllRead(), NoticeOperationResult.failed);
    expect(stateOf(container).unreadCount, 2);
    expect(
      await controller.retryFailedOperation(),
      NoticeOperationResult.succeeded,
    );
    expect(stateOf(container).unreadCount, 0);
    expect(stateOf(container).failedOperation, isNull);
    expect(repository.markAllCalls, 2);
  });

  test(
    'a failed mark-all retry retains its rollback and retry descriptor',
    () async {
      final repository = FakeNoticeRepository(sampleNotices)
        ..failNextMarkAll = true;
      final container = createContainer(repository);
      addTearDown(container.dispose);
      await loadController(container);
      final controller = container.read(noticeListControllerProvider.notifier);

      await controller.markAllRead();
      repository.failNextMarkAll = true;
      expect(
        await controller.retryFailedOperation(),
        NoticeOperationResult.failed,
      );
      expect(stateOf(container).unreadCount, 2);
      expect(
        stateOf(container).failedOperation?.kind,
        NoticeSaveKind.markAllRead,
      );
    },
  );

  test(
    'refresh preserves the selected filter and reloads the full collection',
    () async {
      final repository = FakeNoticeRepository(sampleNotices);
      final fetchGate = Completer<void>();
      final container = createContainer(repository);
      addTearDown(container.dispose);
      await loadController(container);
      final controller = container.read(noticeListControllerProvider.notifier);
      controller.setFilter(NoticeFilter.unread);
      repository.fetchGate = fetchGate;

      final refresh = controller.refresh();
      expect(stateOf(container).isRefreshing, isTrue);
      expect(stateOf(container).filter, NoticeFilter.unread);

      fetchGate.complete();
      await refresh;

      expect(stateOf(container).filter, NoticeFilter.unread);
      expect(stateOf(container).visibleNotices, hasLength(2));
      expect(repository.lastUnreadOnly, isFalse);
    },
  );

  test('load errors can be retried without replacing the repository', () async {
    final repository = FakeNoticeRepository(sampleNotices)
      ..failNextFetch = true;
    final container = createContainer(repository);
    addTearDown(container.dispose);
    final controller = container.read(noticeListControllerProvider.notifier);

    final initial = await container.read(noticeListControllerProvider.future);
    expect(initial.hasLoadError, isTrue);
    expect(initial.notices, isEmpty);

    await controller.retryLoad();
    expect(stateOf(container).hasLoadError, isFalse);
    expect(stateOf(container).notices, hasLength(3));
    expect(repository.fetchCalls, 2);
  });

  test('opening expands the notice and collapses on a second tap', () async {
    final repository = FakeNoticeRepository(sampleNotices);
    final container = createContainer(repository);
    addTearDown(container.dispose);
    await loadController(container);
    final controller = container.read(noticeListControllerProvider.notifier);

    expect(
      await controller.toggleExpandedNotice('n_001'),
      NoticeOperationResult.succeeded,
    );
    expect(stateOf(container).expandedNoticeId, 'n_001');
    expect(stateOf(container).notices.first.isRead, isTrue);

    expect(
      await controller.toggleExpandedNotice('n_001'),
      NoticeOperationResult.ignored,
    );
    expect(stateOf(container).expandedNoticeId, isNull);
    expect(repository.readCalls, 1);
  });
}

ProviderContainer createContainer(FakeNoticeRepository repository) {
  return ProviderContainer(
    overrides: [
      noticeRepositoryProvider.overrideWith((ref) async => repository),
    ],
  );
}

Future<NoticeListState> loadController(ProviderContainer container) {
  return container.read(noticeListControllerProvider.future);
}

NoticeListState stateOf(ProviderContainer container) {
  return container.read(noticeListControllerProvider).requireValue;
}

final sampleNotices = [
  notice('n_001', isRead: false),
  notice('n_002', isRead: true),
  notice('n_003', isRead: false),
];

Notice notice(String id, {required bool isRead}) {
  return Notice(
    id: id,
    category: 'general',
    titleEn: 'Title $id',
    titleBn: 'শিরোনাম $id',
    bodyEn: 'Body $id',
    bodyBn: 'বিবরণ $id',
    publishedAt: '09:00:00',
    isRead: isRead,
  );
}

class FakeNoticeRepository implements NoticeRepository {
  FakeNoticeRepository(List<Notice> notices) : notices = List.of(notices);

  List<Notice> notices;
  Completer<void>? fetchGate;
  Completer<void>? readGate;
  Completer<void>? markAllGate;
  bool failNextFetch = false;
  bool failNextRead = false;
  bool failNextMarkAll = false;
  int fetchCalls = 0;
  int readCalls = 0;
  int markAllCalls = 0;
  bool? lastUnreadOnly;

  @override
  Future<List<Notice>> fetchNotices({bool unreadOnly = false}) async {
    fetchCalls++;
    lastUnreadOnly = unreadOnly;
    final gate = fetchGate;
    fetchGate = null;
    if (gate != null) await gate.future;

    if (failNextFetch) {
      failNextFetch = false;
      throw StateError('fetch failed');
    }

    final result = List<Notice>.of(notices);
    return unreadOnly
        ? result.where((notice) => !notice.isRead).toList(growable: false)
        : result;
  }

  @override
  Future<void> markRead(String id) async {
    readCalls++;
    final gate = readGate;
    readGate = null;
    if (gate != null) await gate.future;

    if (failNextRead) {
      failNextRead = false;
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
    final gate = markAllGate;
    markAllGate = null;
    if (gate != null) await gate.future;

    if (failNextMarkAll) {
      failNextMarkAll = false;
      throw StateError('save all failed');
    }

    final updated = notices.where((notice) => !notice.isRead).length;
    notices = notices
        .map((notice) => notice.copyWith(isRead: true))
        .toList(growable: false);
    return updated;
  }
}
