import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/debug/debug_flags.dart';
import 'mock/mock_notice_adapter.dart';

part 'notice_dio.g.dart';

@Riverpod(keepAlive: true)
Dio noticeDio(Ref ref) {
  final dio = Dio(BaseOptions(baseUrl: 'https://mock.notice101.local'));
  dio.httpClientAdapter = MockNoticeAdapter(
    flags: ref.watch(debugFlagsProvider),
    loadJson: () => rootBundle.loadString('assets/mock/notices.json'),
  );
  return dio;
}
