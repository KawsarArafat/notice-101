import '../../domain/entities/notice.dart';
import 'notice_model.dart';

extension NoticeModelMapper on NoticeModel {
  Notice toDomain() => Notice(
    id: id,
    category: category,
    titleEn: titleEn,
    titleBn: titleBn,
    bodyEn: bodyEn,
    bodyBn: bodyBn,
    publishedAt: publishedAt,
    isRead: isRead,
  );
}
