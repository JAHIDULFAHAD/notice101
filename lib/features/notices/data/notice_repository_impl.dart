import 'package:dio/dio.dart';

import '../domain/notice.dart';
import '../domain/notice_failure.dart';
import '../domain/notice_repository.dart';
import 'notice_api.dart';
import 'notice_dto.dart';
import 'notice_local_store.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl({required this.api, required this.localStore});

  final NoticeApi api;
  final NoticeLocalStore localStore;

  @override
  Future<NoticeFeed> getNotices({bool onlyUnread = false}) async {
    try {
      final res = await api.getNotices(onlyUnread: onlyUnread);
      // The mock server forgets everything on restart, so the
      // locally saved flags win over what the server says.
      final saved = localStore.readFlags();
      var notices = res.notices.map((dto) {
        final notice = _toDomain(dto);
        final savedRead = saved[dto.id];
        return savedRead == null ? notice : notice.copyWith(isRead: savedRead);
      }).toList();

      if (onlyUnread) {
        notices = notices.where((n) => !n.isRead).toList();
      }
      notices.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));

      return NoticeFeed(
        serverTime: DateTime.parse(res.serverTime),
        notices: notices,
      );
    } on DioException catch (e) {
      throw NoticeFailure(e.type.name);
    } on FormatException catch (e) {
      throw NoticeFailure(e.message);
    }
  }

  @override
  Future<void> markRead(String id) async {
    await _call(() => api.markRead(id));
    await localStore.saveFlags([id], isRead: true);
  }

  @override
  Future<void> markUnread(String id) async {
    await _call(() => api.markUnread(id));
    await localStore.saveFlags([id], isRead: false);
  }

  @override
  Future<void> markAllRead(List<String> ids) async {
    await _call(api.markAllRead);
    await localStore.saveFlags(ids, isRead: true);
  }

  Future<void> _call(Future<Object?> Function() request) async {
    try {
      await request();
    } on DioException catch (e) {
      throw NoticeFailure(e.type.name);
    }
  }

  Notice _toDomain(NoticeDto dto) {
    return Notice(
      id: dto.id,
      category: switch (dto.category) {
        'exams' => NoticeCategory.exams,
        'classes' => NoticeCategory.classes,
        _ => NoticeCategory.general,
      },
      titleEn: dto.titleEn,
      titleBn: dto.titleBn,
      bodyEn: dto.bodyEn,
      bodyBn: dto.bodyBn,
      publishedAt: DateTime.parse(dto.publishedAt),
      isRead: dto.isRead,
      link: dto.link,
    );
  }
}
