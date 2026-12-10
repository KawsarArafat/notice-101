class Notice {
  const Notice({
    required this.id,
    required this.category,
    required this.titleEn,
    required this.titleBn,
    required this.bodyEn,
    required this.bodyBn,
    required this.publishedAt,
    required this.isRead,
  });

  final String id;
  final String category;
  final String titleEn;
  final String titleBn;
  final String bodyEn;
  final String bodyBn;
  final String publishedAt;
  final bool isRead;

  Notice copyWith({bool? isRead}) => Notice(
    id: id,
    category: category,
    titleEn: titleEn,
    titleBn: titleBn,
    bodyEn: bodyEn,
    bodyBn: bodyBn,
    publishedAt: publishedAt,
    isRead: isRead ?? this.isRead,
  );
}
