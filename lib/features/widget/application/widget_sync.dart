import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/widget/data/widget_cache.dart';
import 'package:petbridge/features/widget/data/widget_sink.dart';
import 'package:petbridge/features/widget/data/widget_snapshot_source.dart';
import 'package:petbridge/features/widget/domain/widget_view.dart';
import 'package:petbridge/gen/exports.dart';

/// Keeps the home screen widget in step with the backend (spec 6.3). Used
/// by the running app and by the background push handler alike.
class WidgetSync {
  new({
    required this._source,
    required this._cache,
    required this._sink,
    required this._privacy,
    required this._l10n,
    required this._localeTag,
    required this._now,
    this._stillSignedIn,
  });

  final SnapshotFetcher _source;
  final WidgetCache _cache;
  final WidgetSink _sink;
  final Future<bool> Function() _privacy;
  final AppLocalizations Function() _l10n;
  final String Function() _localeTag;
  final DateTime Function() _now;

  /// Checked right before a fetched snapshot is kept: `false` (signed out
  /// meanwhile, e.g. from another isolate) drops it.
  final Future<bool> Function()? _stillSignedIn;

  /// Bumped by [signOut]: a fetch started before it is dropped.
  int _generation = 0;

  /// Fetches started / the newest one kept: an older one never overwrites.
  int _started = 0;
  int _kept = 0;

  /// Every cache write and widget write runs through here, one at a time,
  /// so the last thing written reflects the latest state.
  Future<void> _tail = Future.value();

  Future<void> _locked(Future<void> Function() body) {
    final run = _tail.then((_) => body());
    _tail = run.catchError((Object _) {});
    return run;
  }

  /// Fetches the snapshot (with the cached ETag) and redraws. A failure is
  /// logged and leaves the widget as it was. A result that arrives after a
  /// sign-out, or after a newer fetch was kept, is dropped.
  Future<void> sync() async {
    final generation = _generation;
    final order = ++_started;
    final SnapshotResult result;
    try {
      result = await _source.fetch(etag: await _cache.etag());
    } on Object catch (e) {
      debugPrint('widget: snapshot failed ($e)');
      return;
    }
    await _locked(() async {
      if (generation != _generation || order < _kept) return;
      final still = _stillSignedIn;
      if (still != null && !await still()) return;
      _kept = order;
      switch (result) {
        case SnapshotFresh(:final raw, :final etag):
          await _cache.saveFetch(raw: raw, etag: etag, at: _now());
        case SnapshotUnchanged():
          await _cache.saveFetch(at: _now());
      }
      await _render();
    });
  }

  /// Redraws from the cached snapshot with the privacy setting and the
  /// language as they are now. Nothing cached → nothing written.
  Future<void> rerender() => _locked(_render);

  Future<void> _render() async {
    final raw = await _cache.snapshotRaw();
    if (raw == null) return;
    final WidgetSnapshot snapshot;
    try {
      snapshot = WidgetSnapshot.fromJson(
        jsonDecode(raw) as Map<String, Object?>,
      );
    } on Object catch (e) {
      debugPrint('widget: cached snapshot unreadable ($e)');
      return;
    }
    final view = buildWidgetView(
      l: _l10n(),
      localeTag: _localeTag(),
      snapshot: snapshot,
      fetchedAt: await _cache.fetchedAt() ?? _now(),
      now: _now(),
      privacy: await _privacy(),
      roomTitles: await _cache.roomTitles(),
    );
    await _write(view);
  }

  /// Remembers who owns the rooms the user does not (room id → nickname),
  /// for titles drawn while the app is closed.
  Future<void> saveRoomTitles(Map<String, String> titles) =>
      _locked(() => _cache.saveRoomTitles(titles));

  /// Forgets this user's data and shows the signed-out widget.
  Future<void> signOut() {
    _generation++;
    return _locked(() async {
      await _cache.clear();
      await _write(signedOutView(_l10n()));
    });
  }

  Future<void> _write(WidgetView view) async {
    try {
      await _sink.write(view);
    } on Object catch (e) {
      debugPrint('widget: write failed ($e)');
    }
  }
}
