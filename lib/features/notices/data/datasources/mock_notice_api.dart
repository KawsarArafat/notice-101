import '../models/notice_model.dart';
import '../../domain/services/notice_debug_controls.dart';
import 'notice_asset_data_source.dart';

enum MockNoticeApiFailure { load, save, noticeNotFound }

class MockNoticeApiException implements Exception {
  const MockNoticeApiException(this.failure);

  final MockNoticeApiFailure failure;

  @override
  String toString() => 'MockNoticeApiException($failure)';
}

class MockNoticeApi implements NoticeDebugControls {
  MockNoticeApi({
    required NoticeAssetDataSource dataSource,
    this.requestDelay = const Duration(milliseconds: 500),
    Future<void> Function(Duration)? wait,
  }) : _dataSource = dataSource,
       _wait = wait ?? _defaultWait;

  final NoticeAssetDataSource _dataSource;
  final Future<void> Function(Duration) _wait;
  final Duration requestDelay;

  List<NoticeModel>? _notices;

  @override
  bool failNextLoad = false;
  @override
  bool failNextSave = false;
  @override
  Duration? delayNextLoad;
  @override
  bool emptyNextLoad = false;

  /// Simulates GET /notices and GET /notices?filter=unread.
  Future<Map<String, dynamic>> getNotices({bool unreadOnly = false}) async {
    final returnEmpty = emptyNextLoad;
    emptyNextLoad = false;
    await _beforeRequest(save: false);

    if (returnEmpty) {
      return {
        'server_time': DateTime.now().toUtc().toIso8601String(),
        'notices': <Map<String, dynamic>>[],
      };
    }

    await _ensureLoaded();

    final notices = unreadOnly
        ? _notices!.where((notice) => !notice.isRead)
        : _notices!;

    return {
      'server_time': DateTime.now().toUtc().toIso8601String(),
      'notices': notices.map((notice) => notice.toJson()).toList(),
    };
  }

  /// Simulates POST /notices/{id}/read.
  Future<Map<String, dynamic>> markRead(String id) async {
    await _beforeRequest(save: true);
    await _ensureLoaded();

    final index = _notices!.indexWhere((notice) => notice.id == id);
    if (index == -1) {
      throw const MockNoticeApiException(MockNoticeApiFailure.noticeNotFound);
    }

    _notices![index] = _notices![index].copyWith(isRead: true);
    return {'id': id, 'is_read': true};
  }

  /// Simulates POST /notices/read-all.
  Future<Map<String, dynamic>> markAllRead() async {
    await _beforeRequest(save: true);
    await _ensureLoaded();

    final updated = _notices!.where((notice) => !notice.isRead).length;
    _notices = _notices!
        .map((notice) => notice.copyWith(isRead: true))
        .toList(growable: false);

    return {'updated': updated};
  }

  Future<Set<String>> getReadNoticeIds() async {
    await _ensureLoaded();
    return _notices!
        .where((notice) => notice.isRead)
        .map((notice) => notice.id)
        .toSet();
  }

  Future<void> _beforeRequest({required bool save}) async {
    final shouldFail = save ? failNextSave : failNextLoad;
    final delay = save ? requestDelay : delayNextLoad ?? requestDelay;
    if (save) {
      failNextSave = false;
    } else {
      failNextLoad = false;
      delayNextLoad = null;
    }

    if (delay != Duration.zero) {
      await _wait(delay);
    }

    if (shouldFail) {
      throw MockNoticeApiException(
        save ? MockNoticeApiFailure.save : MockNoticeApiFailure.load,
      );
    }
  }

  Future<void> _ensureLoaded() async {
    _notices ??= await _dataSource.loadNotices();
  }

  static Future<void> _defaultWait(Duration duration) =>
      Future<void>.delayed(duration);
}
