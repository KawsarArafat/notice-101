import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/data/datasources/mock_notice_api.dart';
import 'package:notice_101/features/notices/data/datasources/notice_asset_data_source.dart';
import 'package:notice_101/features/notices/data/repositories/notice_repository_impl.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository_exception.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;
  late MockNoticeApi api;
  late NoticeRepositoryImpl repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    api = MockNoticeApi(
      dataSource: NoticeAssetDataSource(),
      requestDelay: Duration.zero,
    );
    repository = NoticeRepositoryImpl(api: api, preferences: preferences);
  });

  test('loads notices and returns only unread notices when filtered', () async {
    expect(await repository.fetchNotices(), hasLength(12));
    expect(await repository.fetchNotices(unreadOnly: true), hasLength(6));
  });

  test('markRead updates the in-memory API and repository results', () async {
    await repository.markRead('n_001');

    final notices = await repository.fetchNotices();
    final updatedNotice = notices.firstWhere((notice) => notice.id == 'n_001');

    expect(updatedNotice.isRead, isTrue);
  });

  test(
    'markAllRead returns the changed count and persists every read ID',
    () async {
      final updated = await repository.markAllRead();
      final notices = await repository.fetchNotices();

      expect(updated, 6);
      expect(notices.every((notice) => notice.isRead), isTrue);
    },
  );

  test(
    'a one-time load failure is returned as a repository error and retries',
    () async {
      api.failNextLoad = true;

      await expectLater(
        repository.fetchNotices(),
        throwsA(
          isA<NoticeRepositoryException>().having(
            (error) => error.failure,
            'failure',
            NoticeRepositoryFailure.load,
          ),
        ),
      );

      expect(await repository.fetchNotices(), hasLength(12));
    },
  );

  test(
    'a one-time save failure leaves state unchanged and can be retried',
    () async {
      api.failNextSave = true;

      await expectLater(
        repository.markRead('n_001'),
        throwsA(
          isA<NoticeRepositoryException>().having(
            (error) => error.failure,
            'failure',
            NoticeRepositoryFailure.save,
          ),
        ),
      );
      expect(
        (await repository.fetchNotices())
            .firstWhere((notice) => notice.id == 'n_001')
            .isRead,
        isFalse,
      );

      await repository.markRead('n_001');
      expect(
        (await repository.fetchNotices())
            .firstWhere((notice) => notice.id == 'n_001')
            .isRead,
        isTrue,
      );
    },
  );

  test(
    'saved read IDs override the original JSON flags after reinitializing',
    () async {
      await repository.markRead('n_001');

      final restartedApi = MockNoticeApi(
        dataSource: NoticeAssetDataSource(),
        requestDelay: Duration.zero,
      );
      final originalState =
          (await restartedApi.getNotices())['notices'] as List<dynamic>;
      final restartedRepository = NoticeRepositoryImpl(
        api: restartedApi,
        preferences: preferences,
      );
      final restoredNotices = await restartedRepository.fetchNotices();
      final restoredNotice = restoredNotices.firstWhere(
        (notice) => notice.id == 'n_001',
      );

      expect(
        originalState.firstWhere(
          (notice) => notice['id'] == 'n_001',
        )['is_read'],
        isFalse,
      );
      expect(restoredNotice.isRead, isTrue);
    },
  );
}
