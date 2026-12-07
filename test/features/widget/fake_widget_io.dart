import 'dart:async';
import 'dart:convert';

import 'package:petbridge/features/widget/data/widget_cache.dart';
import 'package:petbridge/features/widget/data/widget_launches.dart';
import 'package:petbridge/features/widget/data/widget_sink.dart';
import 'package:petbridge/features/widget/data/widget_snapshot_source.dart';
import 'package:petbridge/features/widget/domain/widget_view.dart';
import 'package:petbridge/gen/exports.dart';

/// A snapshot in the API's JSON shape, with one member called [nickname].
Map<String, Object?> snapshotJson({String nickname = 'Mika'}) => {
  'generated_at': '2026-12-07T11:00:00Z',
  'me': {'pet_type': 'easygoing_alpaca'},
  'rooms': [
    {
      'room_id': 'r1',
      'is_own': true,
      'members': [
        {
          'user_id': 'u2',
          'nickname': nickname,
          'pet_type': 'thinker_owl',
          'presence': 'online',
        },
      ],
      'latest_letter': {
        'from_nickname': nickname,
        'scope': 'room',
        'sent_at': '2026-12-07T10:58:00Z',
      },
    },
  ],
};

SnapshotFresh fresh({String nickname = 'Mika', String? etag = 'W/"e1"'}) {
  final json = snapshotJson(nickname: nickname);
  return SnapshotFresh(WidgetSnapshot.fromJson(json), jsonEncode(json), etag);
}

class FakeWidgetSource implements SnapshotFetcher {
  final List<String?> etags = [];
  Future<SnapshotResult> Function() next = () async => fresh();

  @override
  Future<SnapshotResult> fetch({String? etag}) {
    etags.add(etag);
    return next();
  }
}

class FakeWidgetCache implements WidgetCache {
  String? raw;
  String? tag;
  DateTime? at;
  Map<String, String> titles = {};

  @override
  Future<String?> snapshotRaw() async => raw;

  @override
  Future<String?> etag() async => tag;

  @override
  Future<DateTime?> fetchedAt() async => at;

  @override
  Future<Map<String, String>> roomTitles() async => titles;

  @override
  Future<void> saveFetch({
    required DateTime at,
    String? raw,
    String? etag,
  }) async {
    if (raw != null) {
      this.raw = raw;
      tag = etag;
    }
    this.at = at;
  }

  @override
  Future<void> saveRoomTitles(Map<String, String> titles) async =>
      this.titles = Map.of(titles);

  @override
  Future<void> clear() async {
    raw = null;
    tag = null;
    at = null;
    titles = {};
  }
}

class FakeWidgetSink implements WidgetSink {
  final List<WidgetView> written = [];

  /// The next write waits for this before it lands (ordering tests); only
  /// that one write is held.
  Completer<void>? hold;
  int waiting = 0;
  bool installed = false;
  Exception? installedError;

  WidgetView get last => written.last;

  @override
  Future<void> write(WidgetView view) async {
    final h = hold;
    hold = null;
    if (h != null) {
      waiting++;
      await h.future;
    }
    written.add(view);
  }

  @override
  Future<bool> anyInstalled() async {
    if (installedError != null) throw installedError!;
    return installed;
  }
}

class FakeWidgetLaunches implements WidgetLaunches {
  Uri? first;
  final _clicks = StreamController<Uri>.broadcast();

  void click(Uri uri) => _clicks.add(uri);

  @override
  Future<Uri?> initial() async => first;

  @override
  Stream<Uri> get clicks => _clicks.stream;
}
