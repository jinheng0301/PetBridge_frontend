import 'package:flutter_riverpod/flutter_riverpod.dart';

/// This build's version (`pubspec.yaml` `version` without `+build`), sent as
/// `X-App-Version` and compared with the socket's `min_app_version`.
/// Bootstrap overrides it with the installed package's version.
final appVersionProvider = Provider<String>((_) => '1.0.0');
