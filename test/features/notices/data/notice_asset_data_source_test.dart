import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/data/datasources/notice_asset_data_source.dart';
import 'package:notice_101/features/notices/data/models/notice_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads twelve notices with unique IDs from the asset', () async {
    final dataSource = NoticeAssetDataSource();

    final notices = await dataSource.loadNotices();
    final ids = notices.map((notice) => notice.id).toSet();

    expect(notices, hasLength(12));
    expect(ids, hasLength(12));
  });

  test(
    'deserializes notices and serializes using the original field names',
    () async {
      final content = await rootBundle.loadString('assets/data/notices.json');
      final data = jsonDecode(content) as Map<String, dynamic>;
      final records = data['notices'] as List<dynamic>;
      const requiredFields = {
        'id',
        'category',
        'title_en',
        'title_bn',
        'body_en',
        'body_bn',
        'published_at',
        'is_read',
      };

      for (final record in records) {
        final json = Map<String, dynamic>.from(record as Map<String, dynamic>);
        expect(json.keys, containsAll(requiredFields));

        final notice = NoticeModel.fromJson(json);
        final serialized = notice.toJson();

        expect(serialized, equals(json));
        expect(NoticeModel.fromJson(serialized), equals(notice));
        expect(serialized, contains('title_en'));
        expect(serialized, contains('published_at'));
        expect(serialized, contains('is_read'));
        expect(serialized, isNot(contains('titleEn')));
      }
    },
  );

  test('keeps the five supplied assessment samples unchanged', () async {
    final content = await rootBundle.loadString('assets/data/notices.json');
    final data = jsonDecode(content) as Map<String, dynamic>;
    final notices = data['notices'] as List<dynamic>;

    expect(notices.take(5).toList(), [
      {
        'id': 'n_001',
        'category': 'classes',
        'title_en': 'Class rescheduled',
        'title_bn': 'ক্লাসের সময় পরিবর্তন',
        'body_en': "Tomorrow's Math class moves from 4 PM to 5 PM.",
        'body_bn': 'আগামীকালের গণিত ক্লাস বিকাল ৪টার বদলে ৫টায় হবে।',
        'published_at': '09:45:00',
        'is_read': false,
      },
      {
        'id': 'n_002',
        'category': 'general',
        'title_en': 'Holiday notice',
        'title_bn': 'ছুটির বিজ্ঞপ্তি',
        'body_en': 'Classes will be off on Monday for the national holiday.',
        'body_bn': 'জাতীয় ছুটির কারণে সোমবার ক্লাস বন্ধ থাকবে।',
        'published_at': '11:59:59',
        'is_read': true,
      },
      {
        'id': 'n_003',
        'category': 'exams',
        'title_en': 'Exam reminder',
        'title_bn': 'পরীক্ষার অনুস্মারক',
        'body_en':
            'Model Test 2 starts tomorrow at 10 AM. Be ready 10 minutes early.',
        'body_bn':
            'মডেল টেস্ট ২ আগামীকাল সকাল ১০টায় শুরু হবে। ১০ মিনিট আগে প্রস্তুত থাকুন।',
        'published_at': '16:00:01',
        'is_read': false,
      },
      {
        'id': 'n_004',
        'category': 'general',
        'title_en': 'App update available',
        'title_bn': 'অ্যাপের নতুন সংস্করণ এসেছে',
        'body_en': 'Update the app to get the latest fixes and features.',
        'body_bn': 'সর্বশেষ ফিক্স ও ফিচার পেতে অ্যাপ আপডেট করুন।',
        'published_at': '17:30:00',
        'is_read': true,
      },
      {
        'id': 'n_005',
        'category': 'classes',
        'title_en': 'Live class recording available',
        'title_bn': 'লাইভ ক্লাসের রেকর্ডিং পাওয়া যাচ্ছে',
        'body_en': "Yesterday's English class recording is now available.",
        'body_bn': 'গতকালের ইংরেজি ক্লাসের রেকর্ডিং এখন পাওয়া যাচ্ছে।',
        'published_at': '19:00:00',
        'is_read': true,
      },
    ]);
  });
}
