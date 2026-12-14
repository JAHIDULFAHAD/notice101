import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'notice.dart';

part 'notice_repository.g.dart';

abstract class NoticeRepository {
  Future<NoticeFeed> getNotices({bool onlyUnread = false});

  Future<void> markRead(String id);

  Future<void> markUnread(String id);

  /// [ids] are the notices that were unread, so we can save them locally.
  Future<void> markAllRead(List<String> ids);
}

/// The real implementation lives in the data layer and is plugged in
/// from main.dart. This way the presentation layer only knows this file.
@Riverpod(keepAlive: true)
NoticeRepository noticeRepository(Ref ref) {
  throw UnimplementedError('noticeRepositoryProvider must be overridden');
}
