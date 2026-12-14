import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/notice.dart';
import '../domain/notice_repository.dart';

part 'notices_controller.g.dart';

enum SaveResult { saved, failed, skipped }

@Riverpod(keepAlive: true)
class NoticesController extends _$NoticesController {
  // Ids that have a save going on right now. Used to ignore double taps.
  final Set<String> _saving = {};
  bool _savingAll = false;

  NoticeRepository get _repo => ref.read(noticeRepositoryProvider);

  @override
  Future<NoticeFeed> build() {
    return ref.watch(noticeRepositoryProvider).getNotices();
  }

  /// Pull to refresh. Keeps the old list on screen if it fails.
  Future<bool> refresh() async {
    try {
      final feed = await _repo.getNotices();
      if (ref.mounted) state = AsyncData(feed);
      return true;
    } catch (e, st) {
      // Nothing on screen yet, so show the error view.
      if (ref.mounted && !state.hasValue) state = AsyncError(e, st);
      return false;
    }
  }

  Future<SaveResult> markRead(String id) => _setRead(id, isRead: true);

  Future<SaveResult> markUnread(String id) => _setRead(id, isRead: false);

  Future<SaveResult> markAllRead() async {
    final feed = state.value;
    if (feed == null || _savingAll) return SaveResult.skipped;

    final ids = feed.notices.where((n) => !n.isRead).map((n) => n.id).toList();
    if (ids.isEmpty) return SaveResult.skipped;

    _savingAll = true;
    _updateLocal(ids, isRead: true);
    try {
      await _repo.markAllRead(ids);
      return SaveResult.saved;
    } catch (_) {
      // Only roll back the ones we changed.
      _updateLocal(ids, isRead: false);
      return SaveResult.failed;
    } finally {
      _savingAll = false;
    }
  }

  Future<SaveResult> _setRead(String id, {required bool isRead}) async {
    final notice = state.value?.notices.where((n) => n.id == id).firstOrNull;
    if (notice == null || notice.isRead == isRead || _saving.contains(id)) {
      return SaveResult.skipped;
    }

    _saving.add(id);
    _updateLocal([id], isRead: isRead); // optimistic: change the UI first
    try {
      if (isRead) {
        await _repo.markRead(id);
      } else {
        await _repo.markUnread(id);
      }
      return SaveResult.saved;
    } catch (_) {
      _updateLocal([id], isRead: !isRead); // rollback
      return SaveResult.failed;
    } finally {
      _saving.remove(id);
    }
  }

  void _updateLocal(List<String> ids, {required bool isRead}) {
    final feed = state.value;
    if (feed == null || !ref.mounted) return;
    state = AsyncData(
      feed.copyWith(
        notices: [
          for (final n in feed.notices)
            ids.contains(n.id) ? n.copyWith(isRead: isRead) : n,
        ],
      ),
    );
  }
}
