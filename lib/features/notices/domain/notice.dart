import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice.freezed.dart';

enum NoticeCategory { exams, classes, general }

@freezed
abstract class Notice with _$Notice {
  const Notice._();

  const factory Notice({
    required String id,
    required NoticeCategory category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required DateTime publishedAt,
    required bool isRead,
    String? link,
  }) = _Notice;

  String title(String languageCode) => languageCode == 'bn' ? titleBn : titleEn;

  String body(String languageCode) => languageCode == 'bn' ? bodyBn : bodyEn;
}

/// What one GET returns: the list plus the server's clock,
/// so "2 h ago" is worked out from server time and not the phone's.
@freezed
abstract class NoticeFeed with _$NoticeFeed {
  const NoticeFeed._();

  const factory NoticeFeed({
    required DateTime serverTime,
    required List<Notice> notices,
  }) = _NoticeFeed;

  int get unreadCount => notices.where((n) => !n.isRead).length;
}
