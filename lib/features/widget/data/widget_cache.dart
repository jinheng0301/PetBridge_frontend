import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// The user's last widget snapshot and what goes with it. Belongs to the
/// signed-in user: cleared on sign-out.
abstract interface class WidgetCache {
  Future<String?> snapshotRaw();
  Future<String?> etag();
  Future<DateTime?> fetchedAt();

  /// Room id → owner nickname, for rooms the user does not own.
  Future<Map<String, String>> roomTitles();

  /// Records a fetch at [at]; [raw] and [etag] only when [raw] is given
  /// (a 304 keeps both).
  Future<void> saveFetch({required DateTime at, String? raw, String? etag});
  Future<void> saveRoomTitles(Map<String, String> titles);
  Future<void> clear();
}

class PrefsWidgetCache implements WidgetCache {
  new([SharedPreferencesAsync? prefs])
    : _prefs = prefs ?? SharedPreferencesAsync();

  static const _snapshotKey = 'widget_snapshot';
  static const _etagKey = 'widget_etag';
  static const _titlesKey = 'widget_room_titles';
  static const _fetchedAtKey = 'widget_fetched_at';

  final SharedPreferencesAsync _prefs;

  @override
  Future<String?> snapshotRaw() => _prefs.getString(_snapshotKey);

  @override
  Future<String?> etag() => _prefs.getString(_etagKey);

  @override
  Future<DateTime?> fetchedAt() async {
    final ms = await _prefs.getInt(_fetchedAtKey);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  @override
  Future<Map<String, String>> roomTitles() async {
    final raw = await _prefs.getString(_titlesKey);
    if (raw == null) return {};
    try {
      return (jsonDecode(raw) as Map<String, Object?>).map(
        (k, v) => MapEntry(k, v! as String),
      );
    } on Object {
      return {};
    }
  }

  @override
  Future<void> saveFetch({
    required DateTime at,
    String? raw,
    String? etag,
  }) async {
    if (raw != null) {
      await _prefs.setString(_snapshotKey, raw);
      if (etag == null) {
        await _prefs.remove(_etagKey);
      } else {
        await _prefs.setString(_etagKey, etag);
      }
    }
    await _prefs.setInt(_fetchedAtKey, at.millisecondsSinceEpoch);
  }

  @override
  Future<void> saveRoomTitles(Map<String, String> titles) =>
      _prefs.setString(_titlesKey, jsonEncode(titles));

  @override
  Future<void> clear() => _prefs.clear(
    allowList: {_snapshotKey, _etagKey, _titlesKey, _fetchedAtKey},
  );
}
