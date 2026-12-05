import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/config/error_codes.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/pet/presentation/pet_catalog.dart';
import 'package:petbridge/features/pet/presentation/pet_view.dart';
import 'package:petbridge/features/settings/presentation/language_sheet.dart';

/// The card's warm background (mockup A).
const _cardColor = Color(0xFFFBE3C4);
const _cardInk = Color(0xFF5A4636);

/// The Me tab is the user's profile (design 6.7): a pet card, then the
/// profile rows. Settings are one tap away, behind the gear.
class MeTab extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final session = ref.watch(sessionControllerProvider);
    final me = session is SessionReady ? session.me : null;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final age = switch (me?.ageBand) {
      '13_17' => l.onb_age_teen,
      '18_plus' => l.onb_age_adult,
      _ => null,
    };
    final tz = me?.tz;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.home_tab_me),
        actions: [
          IconButton(
            tooltip: l.settings_title,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(Routes.settings),
          ),
        ],
      ),
      body: ListView(
        children: [
          if (me != null) _PetCard(me: me),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
            child: Text(
              l.me_group_profile,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          ListTile(
            title: Text(l.settings_native_language),
            // The cooldown sentence is long: it goes under the title, so
            // the trailing name fits a phone in every language.
            subtitle: switch (me?.nativeLangNextChangeAt) {
              final next? => Text(
                l.settings_native_language_next(formatDay(l, next)),
                style: muted,
              ),
              null => null,
            },
            trailing: Text('${languageName(me?.nativeLang)} ›', style: muted),
            onTap: () => context.push(Routes.nativeLanguage),
          ),
          if (age != null)
            ListTile(
              title: Text(l.me_age_band),
              trailing: Text(age, style: muted),
            ),
          if (tz != null && tz.isNotEmpty)
            ListTile(
              title: Text(l.me_time_zone),
              trailing: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 180),
                child: Text(
                  tz,
                  style: muted,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

/// The pet, nickname, MBTI and pet name, and the pet's intro: three lines
/// until tapped.
class _PetCard extends StatefulWidget {
  const new({required this.me});

  final Me me;

  @override
  State<_PetCard> createState() => _PetCardState();
}

class _PetCardState extends State<_PetCard> {
  var _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final me = widget.me;
    final pet = me.petType;
    final known = pet != null && isKnownPet(pet);
    final mbti = me.mbti;

    Widget chip(String text) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelMedium?.copyWith(color: _cardInk),
      ),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Material(
        key: const Key('me-card'),
        color: _cardColor,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: known ? () => setState(() => _expanded = !_expanded) : null,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
            child: Column(
              children: [
                if (known)
                  ExcludeSemantics(child: PetView(petType: pet, size: 80)),
                const SizedBox(height: 8),
                Text(
                  me.nickname ?? '-',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: _cardInk,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  alignment: WrapAlignment.center,
                  children: [
                    if (mbti != null) chip(mbti),
                    if (known) chip(petName(l, pet)),
                  ],
                ),
                if (known) ...[
                  const SizedBox(height: 10),
                  Text(
                    petIntro(l, pet),
                    textAlign: TextAlign.center,
                    maxLines: _expanded ? null : 3,
                    overflow: _expanded ? null : TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: _cardInk),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
