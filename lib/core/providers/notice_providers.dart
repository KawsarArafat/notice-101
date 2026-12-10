// Riverpod 2 code generation uses typed Ref aliases that Riverpod 3 removes.
// ignore_for_file: deprecated_member_use_from_same_package

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/notices/data/datasources/mock_notice_api.dart';
import '../../features/notices/data/datasources/notice_asset_data_source.dart';
import '../../features/notices/data/repositories/notice_repository_impl.dart';
import '../../features/notices/domain/repositories/notice_repository.dart';
import '../../features/notices/domain/services/notice_debug_controls.dart';

part 'notice_providers.g.dart';

@Riverpod(keepAlive: true)
NoticeAssetDataSource noticeAssetDataSource(NoticeAssetDataSourceRef ref) {
  return NoticeAssetDataSource();
}

@Riverpod(keepAlive: true)
MockNoticeApi mockNoticeApi(MockNoticeApiRef ref) {
  return MockNoticeApi(dataSource: ref.watch(noticeAssetDataSourceProvider));
}

@Riverpod(keepAlive: true)
NoticeDebugControls noticeDebugControls(NoticeDebugControlsRef ref) {
  return ref.watch(mockNoticeApiProvider);
}

@Riverpod(keepAlive: true)
Future<NoticeRepository> noticeRepository(NoticeRepositoryRef ref) async {
  final preferences = await SharedPreferences.getInstance();
  return NoticeRepositoryImpl(
    api: ref.watch(mockNoticeApiProvider),
    preferences: preferences,
  );
}
