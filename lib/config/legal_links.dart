import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petbridge/config/env.dart';

/// The privacy policy and terms pages; an empty string hides that link.
/// Screens read this rather than [Env] so tests can set them.
final legalLinksProvider = Provider<({String privacy, String terms})>(
  (_) => (privacy: Env.privacyUrl, terms: Env.termsUrl),
);
