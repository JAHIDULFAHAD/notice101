import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../../core/debug/debug_flags.dart';

/// A fake backend plugged into Dio. Dio thinks it is talking to a server,
/// but every request is answered here from assets/mock/notices.json.
///
/// Read flags are kept in memory, so after a POST the next GET
/// returns the new state (until the app is killed).
class MockNoticeAdapter implements HttpClientAdapter {
  MockNoticeAdapter({
    required this.flags,
    required this.loadJson,
    this.checkInternet = true,
    this.loadDelay = const Duration(seconds: 5),
    this.saveDelay = const Duration(milliseconds: 800),
  });

  final DebugFlags flags;
  final Future<String> Function() loadJson;
  final bool checkInternet;
  final Duration loadDelay;
  final Duration saveDelay;

  String? _serverTime;
  List<Map<String, dynamic>>? _notices;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final isGet = options.method == 'GET';
    await Future<void>.delayed(isGet ? loadDelay : saveDelay);

    // It's a fake server, but turning off wifi should still
    // behave like a real network error.
    if (checkInternet && !await _hasInternet()) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'No internet connection',
      );
    }

    await _loadOnce();

    if (isGet && flags.failNextLoad) {
      flags.failNextLoad = false;
      return _json({'message': 'Mock load failed'}, 500);
    }
    if (!isGet && flags.failNextSave) {
      flags.failNextSave = false;
      return _json({'message': 'Mock save failed'}, 500);
    }

    final path = options.uri.path;

    if (isGet && path == '/notices') {
      final onlyUnread = options.uri.queryParameters['filter'] == 'unread';
      var list = onlyUnread
          ? _notices!.where((n) => n['is_read'] == false).toList()
          : _notices!;

      // Empty state: use the "empty response" switch in the debug menu,
      // or comment out the real response by uncommenting this line:
      // list = [];
      if (flags.emptyResponse) list = [];

      return _json({'server_time': _serverTime, 'notices': list});
    }

    if (options.method == 'POST' && path == '/notices/read-all') {
      var updated = 0;
      for (final n in _notices!) {
        if (n['is_read'] == false) {
          n['is_read'] = true;
          updated++;
        }
      }
      return _json({'updated': updated});
    }

    // POST /notices/{id}/read  and  POST /notices/{id}/unread
    final match = RegExp(r'^/notices/([^/]+)/(read|unread)$').firstMatch(path);
    if (options.method == 'POST' && match != null) {
      final id = match.group(1);
      final isRead = match.group(2) == 'read';
      final notice = _notices!.where((n) => n['id'] == id).firstOrNull;
      if (notice == null) {
        return _json({'message': 'Notice not found'}, 404);
      }
      notice['is_read'] = isRead;
      return _json({'id': id, 'is_read': isRead});
    }

    return _json({'message': 'Not found'}, 404);
  }

  Future<void> _loadOnce() async {
    if (_notices != null) return;
    final data = jsonDecode(await loadJson()) as Map<String, dynamic>;
    _serverTime = data['server_time'] as String;
    _notices = (data['notices'] as List).cast<Map<String, dynamic>>();
  }

  Future<bool> _hasInternet() async {
    try {
      final result = await InternetAddress.lookup(
        'example.com',
      ).timeout(const Duration(seconds: 3));
      return result.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  ResponseBody _json(Object body, [int status = 200]) {
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
