import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/network/dio_client.dart';

/// `GET /me/export` (frontend TRD 11.8): the user's data as one JSON file.
abstract interface class ExportRepository {
  /// Downloads the export into a temporary file and returns it. Throws
  /// [AppFailure]; a body that is not one whole JSON object (the server cut
  /// the stream) is `EXPORT_INCOMPLETE`, and no file is left behind.
  Future<File> download({required DateTime now});
}

class ApiExportRepository implements ExportRepository {
  new(this._dio, {required this._tempDir});

  final Dio _dio;
  final Future<Directory> Function() _tempDir;

  static const incomplete = 'EXPORT_INCOMPLETE';

  /// The backend allows the route 60 s; normal requests get 10.
  static const timeout = Duration(seconds: 70);

  @override
  Future<File> download({required DateTime now}) async {
    final Response<String> res;
    try {
      res = await _dio.get<String>(
        '/api/v1/me/export',
        options: Options(
          responseType: ResponseType.plain,
          receiveTimeout: timeout,
        ),
      );
    } on Object catch (e) {
      throw AppFailure.from(e);
    }
    final body = res.data ?? '';
    // Not "ends with }": the cut may fall right after a message's brace.
    try {
      if (jsonDecode(body) is! Map) throw const AppFailure(incomplete);
    } on FormatException {
      throw const AppFailure(incomplete);
    }
    final name =
        _nameFrom(res.headers.value('content-disposition')) ??
        'petbridge-export-${_day(now)}.json';
    final dir = await _tempDir();
    final file = File('${dir.path}${Platform.pathSeparator}$name');
    await file.writeAsString(body, flush: true);
    return file;
  }

  static String _day(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';

  static String _two(int n) => n.toString().padLeft(2, '0');

  /// The file name from `Content-Disposition`, without any directories and
  /// only with safe characters; `null` when there is none.
  static String? _nameFrom(String? header) {
    if (header == null) return null;
    final match = RegExp('filename="?([^";]+)"?').firstMatch(header);
    if (match == null) return null;
    final base = match.group(1)!.split(RegExp(r'[/\\]')).last;
    final safe = base.replaceAll(RegExp('[^A-Za-z0-9._-]'), '');
    return safe.isEmpty || safe.startsWith('.') ? null : safe;
  }
}

final exportRepositoryProvider = Provider<ExportRepository>(
  (ref) => ApiExportRepository(
    ref.watch(dioProvider),
    tempDir: getTemporaryDirectory,
  ),
);
