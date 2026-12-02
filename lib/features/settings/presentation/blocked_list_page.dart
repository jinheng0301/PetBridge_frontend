import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/config/error_codes.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/pet/presentation/pet_catalog.dart';
import 'package:petbridge/features/pet/presentation/pet_view.dart';
import 'package:petbridge/features/safety/application/blocks.dart';

/// `/home/me/blocks`: everyone the user blocked, newest first. "Unblock"
/// acts at once and can be undone for a few seconds.
class BlockedListPage extends ConsumerWidget {
  const new({super.key});

  Future<void> _unblock(
    BuildContext context,
    WidgetRef ref,
    BlockedPerson person,
  ) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final blocks = ref.read(blocksProvider.notifier);
    try {
      await blocks.unblock(person.userId);
    } on AppFailure catch (f) {
      messenger.showSnackBar(SnackBar(content: Text(localizedError(l, f))));
      return;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l.safety_unblocked_toast),
          duration: const Duration(seconds: 3),
          action: SnackBarAction(
            label: l.safety_undo,
            onPressed: () async {
              try {
                await blocks.block(
                  person.userId,
                  nickname: person.nickname,
                  petType: person.petType,
                );
              } on AppFailure catch (f) {
                messenger.showSnackBar(
                  SnackBar(content: Text(localizedError(l, f))),
                );
              }
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final blocks = ref.watch(blocksProvider);
    final Widget body;
    if (blocks.hasValue) {
      final list = blocks.value!;
      body = RefreshIndicator(
        onRefresh: () async {
          try {
            await ref.read(blocksProvider.notifier).refresh();
          } on AppFailure catch (f) {
            if (context.mounted) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(localizedError(l, f))));
            }
          }
        },
        child: list.isEmpty
            ? ListView(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(48),
                    child: Text(
                      l.settings_blocked_empty,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              )
            : ListView(
                children: [
                  for (final person in list)
                    ListTile(
                      key: Key('blocked-${person.userId}'),
                      leading: SizedBox.square(
                        dimension: 40,
                        child:
                            person.petType != null &&
                                isKnownPet(person.petType!)
                            ? PetView(
                                petType: person.petType!,
                                size: 40,
                                animate: false,
                              )
                            : const Icon(Icons.pets),
                      ),
                      title: Text(
                        person.nickname ?? l.chat_sender_deleted,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: TextButton(
                        key: Key('unblock-${person.userId}'),
                        onPressed: () => _unblock(context, ref, person),
                        child: Text(l.safety_unblock),
                      ),
                    ),
                ],
              ),
      );
    } else if (blocks.hasError) {
      body = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(localizedError(l, AppFailure.from(blocks.error!))),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => ref.invalidate(blocksProvider),
              child: Text(l.common_retry),
            ),
          ],
        ),
      );
    } else {
      body = const Center(child: CircularProgressIndicator());
    }
    return Scaffold(
      appBar: AppBar(title: Text(l.settings_blocked_list)),
      body: SafeArea(child: body),
    );
  }
}
