import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petbridge/features/chat/data/chat_repository.dart';
import 'package:petbridge/features/chat/data/chat_store.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';

/// One fixed quick phrase, in every language (spec 6.10).
class Phrase {
  const new({required this.id, required this.texts});

  final String id;

  /// By language tag, e.g. `zh-Hant`.
  final Map<String, String> texts;

  /// The text in [lang]; English when there is none.
  String textFor(String? lang) => texts[lang] ?? texts['en'] ?? '';
}

/// The phrases, as the server's `GET /config/phrases` and the bundled asset
/// have them.
class PhraseBook {
  const new({required this.version, required this.phrases});

  /// `null` unless [json] is a complete, non-empty book.
  static PhraseBook? tryParse(Object? json) {
    try {
      final map = json! as Map<String, Object?>;
      final version = map['version']! as String;
      final phrases = <Phrase>[
        for (final p in map['phrases']! as List<Object?>) _phrase(p),
      ];
      if (version.isEmpty || phrases.isEmpty) return null;
      return PhraseBook(version: version, phrases: phrases);
    } on Object {
      return null;
    }
  }

  static Phrase _phrase(Object? json) {
    final p = json! as Map<String, Object?>;
    return Phrase(
      id: p['id']! as String,
      texts: {
        for (final e in (p['texts']! as Map<String, Object?>).entries)
          e.key: e.value! as String,
      },
    );
  }

  final String version;
  final List<Phrase> phrases;

  Map<String, Object?> toJson() => {
    'version': version,
    'phrases': [
      for (final p in phrases) {'id': p.id, 'texts': p.texts},
    ],
  };
}

const _asset = 'assets/phrases/phrases.json';

/// The book that ships with the app.
Future<PhraseBook> _bundled() async =>
    PhraseBook.tryParse(jsonDecode(await rootBundle.loadString(_asset)))!;

/// What one signed-in user's run has fetched: the book from the server,
/// once, so that it is neither fetched nor lost again.
class _Fetched {
  bool started = false;
  PhraseBook? book;
}

final _fetchedProvider = Provider<_Fetched>((ref) {
  ref.watch(readyUserIdProvider);
  return _Fetched();
});

/// The quick phrases: the cached book, else the bundled one, at once; after
/// that the server is asked once per run for a newer one (by version) and a
/// new book replaces it and is cached. Every failure keeps the book at hand.
final phrasesProvider = FutureProvider<PhraseBook>((ref) async {
  final fetched = ref.watch(_fetchedProvider);
  if (fetched.book case final book?) return book;
  final store = ref.watch(chatStoreProvider);
  final repository = ref.watch(chatRepositoryProvider);

  PhraseBook? book;
  try {
    final cached = await store?.cachedPhrases();
    if (cached != null) book = PhraseBook.tryParse(jsonDecode(cached));
  } on Object {
    // A broken cache is as good as none.
  }
  book ??= await _bundled();

  if (repository != null && !fetched.started) {
    fetched.started = true;
    unawaited(_fetch(ref, fetched, repository, store, book.version));
  }
  return book;
});

Future<void> _fetch(
  Ref ref,
  _Fetched fetched,
  ChatRepository repository,
  ChatStore? store,
  String version,
) async {
  try {
    final fresh = await repository.phrases(version);
    if (fresh == null) return;
    try {
      await store?.savePhrases(fresh.version, jsonEncode(fresh.toJson()));
    } on Object {
      // Shown anyway; the next run asks again.
    }
    fetched.book = fresh;
    if (ref.mounted) ref.invalidateSelf();
  } on Object {
    // Not now: the next run asks again.
  }
}
