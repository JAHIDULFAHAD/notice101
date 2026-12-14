import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/debug/debug_flags.dart';
import 'package:notice_101/features/notices/data/mock/mock_notice_adapter.dart';

void main() {
  late DebugFlags flags;
  late Dio dio;

  setUp(() {
    flags = DebugFlags();
    dio = Dio(BaseOptions(baseUrl: 'https://mock.test'))
      ..httpClientAdapter = MockNoticeAdapter(
        flags: flags,
        loadJson: () => File('assets/mock/notices.json').readAsString(),
        checkInternet: false,
        loadDelay: Duration.zero,
        saveDelay: Duration.zero,
      );
  });

  Future<List<dynamic>> getNotices({bool unread = false}) async {
    final res = await dio.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: unread ? {'filter': 'unread'} : null,
    );
    return res.data!['notices'] as List<dynamic>;
  }

  test('mock data has 12 notices', () async {
    expect(await getNotices(), hasLength(12));
  });

  test('next GET returns the new read state', () async {
    final before = (await getNotices(unread: true)).length;
    final res = await dio.post<Map<String, dynamic>>('/notices/n_001/read');

    expect(res.data, {'id': 'n_001', 'is_read': true});
    expect(await getNotices(unread: true), hasLength(before - 1));
  });

  test('read-all returns how many were updated', () async {
    final unread = (await getNotices(unread: true)).length;
    final res = await dio.post<Map<String, dynamic>>('/notices/read-all');

    expect(res.data, {'updated': unread});
    expect(await getNotices(unread: true), isEmpty);
  });

  test('debug switch fails the next save only once', () async {
    flags.failNextSave = true;

    await expectLater(
      dio.post<Map<String, dynamic>>('/notices/n_001/read'),
      throwsA(isA<DioException>()),
    );
    final res = await dio.post<Map<String, dynamic>>('/notices/n_001/read');
    expect(res.statusCode, 200);
  });
}
