import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/pet/presentation/pet_catalog.dart';
import 'package:petbridge/features/pet/presentation/pet_view.dart';
import 'package:petbridge/features/push/application/in_app_banner.dart';

/// The banner's text for [b] (backend TRD 7.7 wording).
String bannerText(AppLocalizations l, ShownBanner b) {
  final name = b.nickname ?? l.banner_someone;
  return switch (b.kind) {
    BannerKind.message => l.banner_message(name),
    BannerKind.joined => l.banner_member_joined(name),
    BannerKind.checkin => l.banner_checkin(name),
    BannerKind.leaving => l.banner_member_leaving(name),
    BannerKind.returned => l.banner_member_returned(name),
  };
}

/// Lays the in-app banner (design 6.4, look A) over [child]: a white card
/// under the status bar that slides in, goes up when swiped, and opens its
/// page when tapped.
class InAppBannerHost extends ConsumerWidget {
  const new({required this.child, super.key});

  final Widget child;

  static const _slide = Duration(milliseconds: 250);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final banner = ref.watch(inAppBannerProvider);
    final still = MediaQuery.disableAnimationsOf(context);
    final top = MediaQuery.paddingOf(context).top + 8;
    return Stack(
      children: [
        child,
        Positioned(
          left: 12,
          right: 12,
          top: top,
          child: AnimatedSwitcher(
            duration: still ? Duration.zero : _slide,
            transitionBuilder: (child, animation) => SlideTransition(
              position: Tween(
                begin: const Offset(0, -1.5),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
            child: banner == null
                ? const SizedBox.shrink()
                : _BannerCard(key: ObjectKey(banner), banner: banner),
          ),
        ),
      ],
    );
  }
}

class _BannerCard extends ConsumerStatefulWidget {
  const new({required this.banner, super.key});

  final ShownBanner banner;

  @override
  ConsumerState<_BannerCard> createState() => _BannerCardState();
}

class _BannerCardState extends ConsumerState<_BannerCard> {
  var _announced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_announced) return;
    _announced = true;
    final text = bannerText(AppLocalizations.of(context), widget.banner);
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        text,
        Directionality.of(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final b = widget.banner;
    final notifier = ref.read(inAppBannerProvider.notifier);
    final pet = b.petType;
    return GestureDetector(
      onTap: () => notifier.open(b),
      onVerticalDragEnd: (d) {
        if ((d.primaryVelocity ?? 0) < 0) notifier.dismiss();
      },
      child: Material(
        color: Colors.white,
        elevation: 6,
        shadowColor: Colors.black38,
        borderRadius: BorderRadius.circular(14),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                ExcludeSemantics(
                  child: SizedBox.square(
                    dimension: 36,
                    child: pet != null && isKnownPet(pet)
                        ? PetView(petType: pet, size: 36)
                        : DecoratedBox(
                            decoration: BoxDecoration(
                              color: theme.colorScheme.secondaryContainer,
                              shape: BoxShape.circle,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        b.nickname ?? l.banner_someone,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        bannerText(l, b),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.black54,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
