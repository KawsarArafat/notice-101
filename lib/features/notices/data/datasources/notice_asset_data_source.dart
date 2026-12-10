import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/notice_model.dart';

class NoticeAssetDataSource {
  NoticeAssetDataSource({AssetBundle? assetBundle})
    : _assetBundle = assetBundle ?? rootBundle;

  static const _assetPath = 'assets/data/notices.json';

  final AssetBundle _assetBundle;

  Future<List<NoticeModel>> loadNotices() async {
    final content = await _assetBundle.loadString(_assetPath);
    final data = jsonDecode(content) as Map<String, dynamic>;
    final notices = data['notices'] as List<dynamic>;

    return notices
        .map((notice) => NoticeModel.fromJson(notice as Map<String, dynamic>))
        .toList(growable: false);
  }
}
