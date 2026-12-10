import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/notice.dart';
import '../../domain/repositories/notice_repository.dart';
import '../../domain/repositories/notice_repository_exception.dart';
import '../datasources/mock_notice_api.dart';
import '../models/notice_model.dart';
import '../models/notice_model_mapper.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl({
    required MockNoticeApi api,
    required SharedPreferences preferences,
  }) : _api = api,
       _preferences = preferences;

  static const _readIdsKey = 'notice_read_ids';

  final MockNoticeApi _api;
  final SharedPreferences _preferences;

  @override
  Future<List<Notice>> fetchNotices({bool unreadOnly = false}) async {
    try {
      final response = await _api.getNotices(unreadOnly: unreadOnly);
      final records = response['notices'] as List<dynamic>;
      final savedReadIds = _preferences.getStringList(_readIdsKey);
      final notices = records.map((record) {
        final json = Map<String, dynamic>.from(record as Map<String, dynamic>);
        final model = NoticeModel.fromJson(json);
        final restoredModel = savedReadIds == null
            ? model
            : model.copyWith(isRead: savedReadIds.contains(model.id));
        return restoredModel.toDomain();
      });

      return notices
          .where((notice) => !unreadOnly || !notice.isRead)
          .toList(growable: false);
    } catch (_) {
      throw const NoticeRepositoryException(NoticeRepositoryFailure.load);
    }
  }

  @override
  Future<void> markRead(String id) async {
    try {
      await _api.markRead(id);
      await _persistReadIds();
    } catch (_) {
      throw const NoticeRepositoryException(NoticeRepositoryFailure.save);
    }
  }

  @override
  Future<int> markAllRead() async {
    try {
      final response = await _api.markAllRead();
      await _persistReadIds();
      return response['updated'] as int;
    } catch (_) {
      throw const NoticeRepositoryException(NoticeRepositoryFailure.save);
    }
  }

  Future<void> _persistReadIds() async {
    final readIds = await _api.getReadNoticeIds();
    final sortedIds = readIds.toList()..sort();
    final saved = await _preferences.setStringList(_readIdsKey, sortedIds);

    if (!saved) {
      throw const NoticeRepositoryException(NoticeRepositoryFailure.save);
    }
  }
}
