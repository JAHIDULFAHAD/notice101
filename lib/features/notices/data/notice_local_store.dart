import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Saves read flags on the phone so they survive an app restart.
/// Stored as one JSON map: { "n_001": true, "n_002": false, ... }
class NoticeLocalStore {
  NoticeLocalStore(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'notice_read_flags';

  Map<String, bool> readFlags() {
    final raw = _prefs.getString(_key);
    if (raw == null) return {};
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return map.map((id, value) => MapEntry(id, value as bool));
    } catch (_) {
      // Broken data should not crash the app, just start fresh.
      return {};
    }
  }

  Future<void> saveFlags(Iterable<String> ids, {required bool isRead}) async {
    final flags = readFlags();
    for (final id in ids) {
      flags[id] = isRead;
    }
    await _prefs.setString(_key, jsonEncode(flags));
  }
}
