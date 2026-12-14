import 'package:dio/dio.dart';

import 'notice_dto.dart';

/// Thin wrapper around the endpoints. It doesn't care if the
/// server is real or the mock adapter.
class NoticeApi {
  NoticeApi(this._dio);

  final Dio _dio;

  Future<NoticeListResponse> getNotices({bool onlyUnread = false}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: onlyUnread ? {'filter': 'unread'} : null,
    );
    return NoticeListResponse.fromJson(res.data!);
  }

  Future<void> markRead(String id) async {
    await _dio.post<Map<String, dynamic>>('/notices/$id/read');
  }

  Future<void> markUnread(String id) async {
    await _dio.post<Map<String, dynamic>>('/notices/$id/unread');
  }

  Future<int> markAllRead() async {
    final res = await _dio.post<Map<String, dynamic>>('/notices/read-all');
    return res.data!['updated'] as int;
  }
}
