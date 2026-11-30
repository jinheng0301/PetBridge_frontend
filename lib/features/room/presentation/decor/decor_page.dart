import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/config/error_codes.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/room/application/decor_catalog_provider.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/presentation/decor/decor_layer.dart';
import 'package:petbridge/features/room/presentation/decor/decor_names.dart';

/// `/room/:id/decor`: the room's energy and the twelve decorations, the
/// unlocked ones in colour and the rest as silhouettes with their unlock
/// energy (spec 5.4).
class DecorPage extends ConsumerWidget {
  const new({required this.roomId, super.key});

  final String roomId;

  static const _ink = Color(0xFF5A4636);
  static const _muted = Color(0xFFA89584);
  static const _cell = Color(0xFFFFF7EE);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final catalog = ref.watch(decorCatalogProvider(roomId));

    final Widget body;
    if (catalog.hasValue) {
      body = _grid(context, l, catalog.requireValue);
    } else if (catalog.hasError) {
      if (AppFailure.from(catalog.error!).code == 'ROOM_NOT_FOUND') {
        // The room is gone: back to the room tab, like the other room pages.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) context.go(Routes.home);
        });
      }
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                localizedError(l, AppFailure.from(catalog.error!)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => ref.invalidate(decorCatalogProvider(roomId)),
                child: Text(l.common_retry),
              ),
            ],
          ),
        ),
      );
    } else {
      body = const Center(child: CircularProgressIndicator());
    }
    return Scaffold(
      appBar: AppBar(title: Text(l.decor_title)),
      body: body,
    );
  }

  Widget _grid(BuildContext context, AppLocalizations l, DecorCatalog c) {
    final text = Theme.of(context).textTheme;
    final next = c.nextThreshold;
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      children: [
        Row(
          children: [
            const Icon(Icons.bolt, size: 16, color: Color(0xFFFF8A5C)),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                next == null
                    ? l.decor_header_all(c.energyTotal)
                    : l.decor_header(c.energyTotal, next),
                style: text.labelMedium?.copyWith(color: _ink),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 3,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 0.82,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final item in c.items)
              _DecorCell(
                key: ValueKey('decor-cell-${item.itemId}'),
                item: item,
              ),
          ],
        ),
      ],
    );
  }
}

class _DecorCell extends StatelessWidget {
  const new({required this.item, super.key});

  final DecorEntry item;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locked = item.unlockedAt == null;
    final small = Theme.of(context).textTheme.labelSmall;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: DecorPage._cell,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
        child: Column(
          children: [
            Expanded(
              child: DecorThumb(itemId: item.itemId, locked: locked),
            ),
            const SizedBox(height: 4),
            Text(
              decorName(l, item.itemId),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: small?.copyWith(
                color: locked ? DecorPage._muted : DecorPage._ink,
              ),
            ),
            if (locked)
              Text(
                l.decor_locked(item.threshold),
                maxLines: 2,
                textAlign: TextAlign.center,
                style: small?.copyWith(color: DecorPage._muted, fontSize: 9.5),
              ),
          ],
        ),
      ),
    );
  }
}
