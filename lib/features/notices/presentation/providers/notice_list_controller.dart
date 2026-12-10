import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/providers/notice_providers.dart';
import '../../domain/entities/notice.dart';
import '../../domain/repositories/notice_repository.dart';
import 'notice_list_state.dart';

part 'notice_list_controller.g.dart';

@Riverpod(keepAlive: true)
class NoticeListController extends _$NoticeListController {
  NoticeRepository? _repositoryInstance;
  bool _saveInProgress = false;

  @override
  Future<NoticeListState> build() async {
    try {
      final repository = await ref.watch(noticeRepositoryProvider.future);
      _repositoryInstance = repository;
      final notices = await repository.fetchNotices();
      return NoticeListState(notices: notices);
    } catch (_) {
      return const NoticeListState(hasLoadError: true);
    }
  }

  void setFilter(NoticeFilter filter) {
    final current = state.valueOrNull;
    if (current == null || current.filter == filter) return;

    state = AsyncData(current.copyWith(filter: filter));
  }

  Future<void> refresh() async {
    final current = state.valueOrNull;
    if (current == null || current.isRefreshing || _saveInProgress) return;

    state = AsyncData(
      current.copyWith(isRefreshing: true, hasLoadError: false),
    );

    try {
      final repository = await _getRepository();
      final notices = await repository.fetchNotices();
      final latest = state.valueOrNull ?? current;
      final expandedId =
          notices.any((notice) => notice.id == latest.expandedNoticeId)
          ? latest.expandedNoticeId
          : null;

      state = AsyncData(
        latest.copyWith(
          notices: notices,
          expandedNoticeId: expandedId,
          isRefreshing: false,
          hasLoadError: false,
        ),
      );
    } catch (_) {
      final latest = state.valueOrNull ?? current;
      state = AsyncData(
        latest.copyWith(isRefreshing: false, hasLoadError: true),
      );
    }
  }

  Future<void> retryLoad() => refresh();

  Future<NoticeOperationResult> toggleExpandedNotice(String id) async {
    final current = state.valueOrNull;
    if (current == null) return NoticeOperationResult.ignored;

    if (current.expandedNoticeId == id) {
      state = AsyncData(current.copyWith(expandedNoticeId: null));
      return NoticeOperationResult.ignored;
    }

    if (current.isRefreshing || _saveInProgress) {
      return NoticeOperationResult.ignored;
    }
    if (!current.notices.any((notice) => notice.id == id)) {
      return NoticeOperationResult.ignored;
    }

    state = AsyncData(current.copyWith(expandedNoticeId: id));
    return markNoticeRead(id);
  }

  Future<NoticeOperationResult> markNoticeRead(String id) {
    return _markNoticeRead(id, isRetry: false);
  }

  Future<NoticeOperationResult> markAllRead() {
    return _markAllRead(isRetry: false);
  }

  Future<NoticeOperationResult> retryFailedOperation() async {
    if (_saveInProgress) return NoticeOperationResult.ignored;

    final current = state.valueOrNull;
    final failedOperation = current?.failedOperation;
    if (current == null || failedOperation == null) {
      return NoticeOperationResult.ignored;
    }

    switch (failedOperation.kind) {
      case NoticeSaveKind.markRead:
        final id = failedOperation.noticeId!;
        final notice = _findNotice(current.notices, id);
        if (notice == null || notice.isRead) {
          state = AsyncData(current.copyWith(failedOperation: null));
          return NoticeOperationResult.ignored;
        }
        return _markNoticeRead(id, isRetry: true);
      case NoticeSaveKind.markAllRead:
        if (current.unreadCount == 0) {
          state = AsyncData(current.copyWith(failedOperation: null));
          return NoticeOperationResult.ignored;
        }
        return _markAllRead(isRetry: true);
    }
  }

  Future<NoticeOperationResult> _markNoticeRead(
    String id, {
    required bool isRetry,
  }) async {
    final current = state.valueOrNull;
    if (current == null || current.isRefreshing || _saveInProgress) {
      return NoticeOperationResult.ignored;
    }

    final previousNotice = _findNotice(current.notices, id);
    if (previousNotice == null || previousNotice.isRead) {
      return NoticeOperationResult.ignored;
    }

    _saveInProgress = true;
    state = AsyncData(
      current.copyWith(
        notices: current.notices
            .map(
              (notice) =>
                  notice.id == id ? notice.copyWith(isRead: true) : notice,
            )
            .toList(growable: false),
        savingNoticeId: id,
        failedOperation: isRetry ? current.failedOperation : null,
      ),
    );

    try {
      final repository = await _getRepository();
      await repository.markRead(id);
      final latest = state.valueOrNull ?? current;
      state = AsyncData(
        latest.copyWith(savingNoticeId: null, failedOperation: null),
      );
      return NoticeOperationResult.succeeded;
    } catch (_) {
      final latest = state.valueOrNull ?? current;
      state = AsyncData(
        latest.copyWith(
          notices: latest.notices
              .map((notice) => notice.id == id ? previousNotice : notice)
              .toList(growable: false),
          savingNoticeId: null,
          failedOperation: FailedNoticeOperation.markRead(id),
        ),
      );
      return NoticeOperationResult.failed;
    } finally {
      _saveInProgress = false;
    }
  }

  Future<NoticeOperationResult> _markAllRead({required bool isRetry}) async {
    final current = state.valueOrNull;
    if (current == null ||
        current.isRefreshing ||
        _saveInProgress ||
        current.unreadCount == 0) {
      return NoticeOperationResult.ignored;
    }

    final previousNotices = current.notices;
    _saveInProgress = true;
    state = AsyncData(
      current.copyWith(
        notices: current.notices
            .map((notice) => notice.copyWith(isRead: true))
            .toList(growable: false),
        savingNoticeId: null,
        isMarkAllReadPending: true,
        failedOperation: isRetry ? current.failedOperation : null,
      ),
    );

    try {
      final repository = await _getRepository();
      await repository.markAllRead();
      final latest = state.valueOrNull ?? current;
      state = AsyncData(
        latest.copyWith(isMarkAllReadPending: false, failedOperation: null),
      );
      return NoticeOperationResult.succeeded;
    } catch (_) {
      final latest = state.valueOrNull ?? current;
      state = AsyncData(
        latest.copyWith(
          notices: previousNotices,
          isMarkAllReadPending: false,
          failedOperation: const FailedNoticeOperation.markAllRead(),
        ),
      );
      return NoticeOperationResult.failed;
    } finally {
      _saveInProgress = false;
    }
  }

  Future<NoticeRepository> _getRepository() async {
    final existing = _repositoryInstance;
    if (existing != null) return existing;

    try {
      final repository = await ref.read(noticeRepositoryProvider.future);
      _repositoryInstance = repository;
      return repository;
    } catch (_) {
      ref.invalidate(noticeRepositoryProvider);
      final repository = await ref.read(noticeRepositoryProvider.future);
      _repositoryInstance = repository;
      return repository;
    }
  }

  Notice? _findNotice(List<Notice> notices, String id) {
    for (final notice in notices) {
      if (notice.id == id) return notice;
    }
    return null;
  }
}
