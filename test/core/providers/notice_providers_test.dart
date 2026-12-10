import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/core/providers/notice_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('provides a repository backed by the bundled notice data', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final repository = await container.read(noticeRepositoryProvider.future);
    final notices = await repository.fetchNotices();

    expect(notices, hasLength(12));
  });
}
