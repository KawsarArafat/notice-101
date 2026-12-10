enum NoticeRepositoryFailure { load, save }

class NoticeRepositoryException implements Exception {
  const NoticeRepositoryException(this.failure);

  final NoticeRepositoryFailure failure;

  @override
  String toString() => 'NoticeRepositoryException($failure)';
}
