import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/data/datasources/mock_notice_api.dart';
import 'package:notice_101/features/notices/data/datasources/notice_asset_data_source.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockNoticeApi api;

  setUp(() {
    api = MockNoticeApi(
      dataSource: NoticeAssetDataSource(),
      requestDelay: Duration.zero,
    );
  });

  test('loads all notices in the documented response shape', () async {
    final response = await api.getNotices();

    expect(response.keys, containsAll(['server_time', 'notices']));
    expect(response['server_time'], isA<String>());
    expect(response['notices'], hasLength(12));
  });

  test('filters unread notices', () async {
    final response = await api.getNotices(unreadOnly: true);
    final notices = response['notices'] as List<dynamic>;

    expect(notices, hasLength(6));
    expect(notices.every((notice) => notice['is_read'] == false), isTrue);
  });

  test(
    'a successful individual read updates subsequent GET responses',
    () async {
      final response = await api.markRead('n_001');
      final notices = (await api.getNotices())['notices'] as List<dynamic>;
      final updatedNotice = notices.firstWhere(
        (notice) => notice['id'] == 'n_001',
      );

      expect(response, {'id': 'n_001', 'is_read': true});
      expect(updatedNotice['is_read'], isTrue);
    },
  );

  test('mark all reports the changed count and updates all notices', () async {
    final response = await api.markAllRead();
    final notices = (await api.getNotices())['notices'] as List<dynamic>;

    expect(response, {'updated': 6});
    expect(notices.every((notice) => notice['is_read'] == true), isTrue);
  });

  test('the next load fails once and the following load succeeds', () async {
    api.failNextLoad = true;

    await expectLater(
      api.getNotices(),
      throwsA(
        isA<MockNoticeApiException>().having(
          (error) => error.failure,
          'failure',
          MockNoticeApiFailure.load,
        ),
      ),
    );

    expect((await api.getNotices())['notices'], hasLength(12));
  });

  test('the next save fails once and the following save succeeds', () async {
    api.failNextSave = true;

    await expectLater(
      api.markRead('n_001'),
      throwsA(
        isA<MockNoticeApiException>().having(
          (error) => error.failure,
          'failure',
          MockNoticeApiFailure.save,
        ),
      ),
    );

    expect((await api.markRead('n_001'))['is_read'], isTrue);
  });

  test(
    'the next empty response is one-shot and leaves the source intact',
    () async {
      api.emptyNextLoad = true;

      expect((await api.getNotices())['notices'], isEmpty);
      expect((await api.getNotices())['notices'], hasLength(12));
    },
  );

  test('the next load delay is one-shot', () async {
    final waits = <Duration>[];
    api = MockNoticeApi(
      dataSource: NoticeAssetDataSource(),
      requestDelay: Duration.zero,
      wait: (duration) async => waits.add(duration),
    )..delayNextLoad = const Duration(seconds: 5);

    await api.getNotices();
    await api.getNotices();

    expect(waits, [const Duration(seconds: 5)]);
  });
}
