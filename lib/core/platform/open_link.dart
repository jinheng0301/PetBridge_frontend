import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens [uri] outside the app; `false` when nothing could open it.
typedef OpenLink = Future<bool> Function(Uri uri);

/// The system browser. Tests override it.
final openLinkProvider = Provider<OpenLink>(
  (_) => (uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Object {
      return false;
    }
  },
);
