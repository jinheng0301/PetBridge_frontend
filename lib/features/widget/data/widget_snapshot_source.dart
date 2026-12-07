import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/gen/exports.dart';

/// What a snapshot request found.
sealed class SnapshotResult {
  const new();
}

/// A new snapshot: parsed, as JSON text to cache, and its ETag.
final class SnapshotFresh extends SnapshotResult {
  const new(this.snapshot, this.raw, this.etag);

  final WidgetSnapshot snapshot;
  final String raw;
  final String? etag;
}

/// 304: the snapshot is the one of the ETag sent.
final class SnapshotUnchanged extends SnapshotResult {
  const new();
}

abstract interface class SnapshotFetcher {
  Future<SnapshotResult> fetch({String? etag});
}

/// `GET /widget/snapshot` (backend TRD 7.6). Not the generated client: it
/// neither exposes the ETag header nor accepts a 304.
class WidgetSnapshotSource implements SnapshotFetcher {
  new(this._dio);

  final Dio _dio;

  @override
  Future<SnapshotResult> fetch({String? etag}) async {
    try {
      final res = await _dio.get<Object?>(
        '/api/v1/widget/snapshot',
        options: Options(
          headers: {'If-None-Match': ?etag},
          validateStatus: (s) => s == 200 || s == 304,
        ),
      );
      if (res.statusCode == 304) return const SnapshotUnchanged();
      final body = res.data;
      final map = body is String ? jsonDecode(body) : body;
      if (map is! Map<String, Object?> ||
          map['data'] is! Map<String, Object?>) {
        throw const AppFailure(AppFailure.unknown);
      }
      final data = map['data']! as Map<String, Object?>;
      return SnapshotFresh(
        WidgetSnapshot.fromJson(data),
        jsonEncode(data),
        res.headers.value('etag'),
      );
    } on Object catch (e) {
      throw AppFailure.from(e);
    }
  }
}
