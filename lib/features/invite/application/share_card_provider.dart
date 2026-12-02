import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show FutureProviderFamily;
import 'package:petbridge/features/invite/application/share_card.dart';
import 'package:petbridge/features/invite/data/invite_repository.dart';

/// The share card of one of the user's codes; reloads each time the share
/// page opens.
final FutureProviderFamily<ShareCard, String> shareCardProvider = FutureProvider
    .autoDispose
    .family(
      (ref, code) => ref.watch(inviteRepositoryProvider).shareCard(code),
      retry: (_, _) => null,
    );
