import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/notice.dart';

part 'notice_list_state.freezed.dart';

enum NoticeFilter { all, unread }

enum NoticeSaveKind { markRead, markAllRead }

enum NoticeOperationResult { succeeded, failed, ignored }

class FailedNoticeOperation {
  const FailedNoticeOperation.markRead(String id)
    : kind = NoticeSaveKind.markRead,
      noticeId = id;

  const FailedNoticeOperation.markAllRead()
    : kind = NoticeSaveKind.markAllRead,
      noticeId = null;

  final NoticeSaveKind kind;
  final String? noticeId;
}

@freezed
abstract class NoticeListState with _$NoticeListState {
  const NoticeListState._();

  const factory NoticeListState({
    @Default([]) List<Notice> notices,
    @Default(NoticeFilter.all) NoticeFilter filter,
    String? expandedNoticeId,
    @Default(false) bool isRefreshing,
    @Default(false) bool hasLoadError,
    String? savingNoticeId,
    @Default(false) bool isMarkAllReadPending,
    FailedNoticeOperation? failedOperation,
  }) = _NoticeListState;

  List<Notice> get visibleNotices {
    if (filter == NoticeFilter.all) return notices;
    return notices.where((notice) => !notice.isRead).toList(growable: false);
  }

  int get unreadCount => notices.where((notice) => !notice.isRead).length;

  bool get hasNoUnreadNotices => unreadCount == 0;

  bool get isSaving => savingNoticeId != null || isMarkAllReadPending;
}
