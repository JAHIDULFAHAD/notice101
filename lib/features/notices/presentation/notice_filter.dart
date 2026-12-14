import '../domain/notice.dart';

enum NoticeFilter {
  all('filter.all'),
  unread('filter.unread'),
  exams('category.exams'),
  classes('category.classes'),
  general('category.general');

  const NoticeFilter(this.labelKey);

  final String labelKey;

  /// [keepId] is the notice that is open right now. In the Unread tab we
  /// keep it on screen after it gets marked read, otherwise it would
  /// disappear the moment you tap it.
  bool matches(Notice notice, {String? keepId}) {
    return switch (this) {
      NoticeFilter.all => true,
      NoticeFilter.unread => !notice.isRead || notice.id == keepId,
      NoticeFilter.exams => notice.category == NoticeCategory.exams,
      NoticeFilter.classes => notice.category == NoticeCategory.classes,
      NoticeFilter.general => notice.category == NoticeCategory.general,
    };
  }
}
