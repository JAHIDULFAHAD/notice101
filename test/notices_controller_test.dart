import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_failure.dart';
import 'package:notice_101/features/notices/domain/notice_repository.dart';
import 'package:notice_101/features/notices/presentation/notices_controller.dart';

Notice _notice(String id, {bool isRead = false}) => Notice(
  id: id,
  category: NoticeCategory.general,
  titleEn: 'Title $id',
  titleBn: 'শিরোনাম $id',
  bodyEn: 'Body',
  bodyBn: 'বিস্তারিত',
  publishedAt: DateTime(2026, 12, 14, 9),
  isRead: isRead,
);

class FakeRepo implements NoticeRepository {
  bool failSaves = false;
  int saveCalls = 0;
  Completer<void>? saveGate;

  @override
  Future<NoticeFeed> getNotices({bool onlyUnread = false}) async {
    return NoticeFeed(
      serverTime: DateTime(2026, 12, 14, 12),
      notices: [_notice('a'), _notice('b'), _notice('c', isRead: true)],
    );
  }

  Future<void> _save() async {
    saveCalls++;
    if (saveGate != null) await saveGate!.future;
    if (failSaves) throw const NoticeFailure('test');
  }

  @override
  Future<void> markRead(String id) => _save();

  @override
  Future<void> markUnread(String id) => _save();

  @override
  Future<void> markAllRead(List<String> ids) => _save();
}

void main() {
  late FakeRepo repo;
  late ProviderContainer container;

  setUp(() async {
    repo = FakeRepo();
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [noticeRepositoryProvider.overrideWithValue(repo)],
    );
    await container.read(noticesControllerProvider.future);
  });

  tearDown(() => container.dispose());

  NoticesController controller() =>
      container.read(noticesControllerProvider.notifier);
  NoticeFeed feed() => container.read(noticesControllerProvider).requireValue;

  test('mark read updates the list before the save finishes', () async {
    repo.saveGate = Completer();
    final future = controller().markRead('a');

    expect(feed().unreadCount, 1);

    repo.saveGate!.complete();
    expect(await future, SaveResult.saved);
    expect(feed().unreadCount, 1);
  });

  test('failed save rolls the notice back to unread', () async {
    repo.failSaves = true;

    expect(await controller().markRead('a'), SaveResult.failed);
    expect(feed().notices.firstWhere((n) => n.id == 'a').isRead, isFalse);
    expect(feed().unreadCount, 2);
  });

  test('double tap only sends one save', () async {
    repo.saveGate = Completer();
    final first = controller().markRead('a');
    final second = controller().markRead('a');
    repo.saveGate!.complete();

    expect(await second, SaveResult.skipped);
    expect(await first, SaveResult.saved);
    expect(repo.saveCalls, 1);
  });

  test('mark all read rolls back only the notices it changed', () async {
    repo.failSaves = true;

    expect(await controller().markAllRead(), SaveResult.failed);
    final notices = feed().notices;
    expect(notices.firstWhere((n) => n.id == 'a').isRead, isFalse);
    expect(notices.firstWhere((n) => n.id == 'b').isRead, isFalse);
    expect(notices.firstWhere((n) => n.id == 'c').isRead, isTrue);
  });
}
