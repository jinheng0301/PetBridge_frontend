import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show FutureProviderFamily;
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/application/room_view.dart';
import 'package:petbridge/features/room/data/room_repository.dart';

/// `GET /rooms/{id}/decor` for the decorations page. Fetched again whenever
/// the room unlocks something while the page is open (spec decision 5).
final FutureProviderFamily<DecorCatalog, String> decorCatalogProvider =
    FutureProvider.autoDispose.family<DecorCatalog, String>(
      // No automatic retry: the page shows the error and offers "Try again".
      retry: (_, _) => null,
      (ref, roomId) {
        ref.watch(roomViewProvider(roomId).select((v) => v?.decor.length ?? 0));
        return ref.read(roomRepositoryProvider).listDecor(roomId);
      },
    );
