import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/config/env.dart';
import 'package:petbridge/config/error_codes.dart';
import 'package:petbridge/core/analytics/analytics.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/invite/application/codes.dart';
import 'package:petbridge/features/invite/application/invite_code.dart';
import 'package:petbridge/features/invite/application/share_card.dart';
import 'package:petbridge/features/invite/application/share_card_provider.dart';
import 'package:petbridge/features/invite/data/poster_sink.dart';
import 'package:petbridge/features/invite/presentation/widgets/poster_canvas.dart';
import 'package:petbridge/features/push/presentation/push_prompt.dart';

/// `/share/:code`: the poster for one of the user's unused codes, with
/// "Save to gallery" and "Share".
class SharePage extends ConsumerWidget {
  const new({required this.code, super.key});

  /// The route parameter, as given.
  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final valid = validCodeParam(code);

    final Widget body;
    if (valid == null) {
      body = _Unavailable(text: l.share_unavailable);
    } else {
      final card = ref.watch(shareCardProvider(valid));
      body = switch (card) {
        AsyncData(:final value) when value.status == CodeStatus.unused =>
          _Poster(card: value),
        AsyncData() => _Unavailable(text: l.share_card_expired),
        AsyncError(:final error)
            when AppFailure.from(error).code == 'CODE_NOT_FOUND' =>
          _Unavailable(text: l.share_card_expired),
        AsyncError(:final error) => _LoadFailed(
          code: valid,
          failure: AppFailure.from(error),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      };
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.share_title)),
      body: SafeArea(child: body),
    );
  }
}

/// The codes could not be loaded, so whether [SharePage.code] can be
/// shared is unknown.
class _LoadFailed extends ConsumerWidget {
  const new({required this.code, required this.failure});

  final String code;
  final AppFailure failure;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(localizedError(l, failure), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => ref.invalidate(shareCardProvider(code)),
              child: Text(l.common_retry),
            ),
          ],
        ),
      ),
    );
  }
}

class _Unavailable extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(text, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () =>
                  context.canPop() ? context.pop() : context.go(Routes.homeBag),
              child: Text(MaterialLocalizations.of(context).backButtonTooltip),
            ),
          ],
        ),
      ),
    );
  }
}

class _Poster extends ConsumerStatefulWidget {
  const new({required this.card});

  final ShareCard card;

  @override
  ConsumerState<_Poster> createState() => _PosterState();
}

class _PosterState extends ConsumerState<_Poster> {
  final GlobalKey _boundary = GlobalKey();
  var _busy = false;

  String get _link => shareLink(Env.shareBaseUrl, widget.card.code);

  /// Captures the poster and hands it to [use]; any failure is reported.
  Future<void> _withPng(
    Future<String?> Function(Uint8List png, AppLocalizations l) use,
  ) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    String? message;
    try {
      message = await use(await capturePng(_boundary), l);
    } on Object {
      message = l.share_failed;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
    // The first share is a moment to offer pushes (design 6.3).
    if (mounted) unawaited(maybeAskForPush(context, ref));
  }

  Future<void> _save() => _withPng((png, l) async {
    final result = await ref.read(posterSinkProvider).saveToGallery(png);
    if (result == SaveResult.saved) {
      ref
          .read(analyticsProvider)
          .log(AnalyticsEvent.codeShared(channel: 'save'));
    }
    return switch (result) {
      SaveResult.saved => l.share_saved,
      SaveResult.denied => l.share_denied,
    };
  });

  Future<void> _share() => _withPng((png, l) async {
    final text = l.share_text(formatCode(widget.card.code), _link);
    if (await ref.read(posterSinkProvider).share(png, text)) {
      ref
          .read(analyticsProvider)
          .log(AnalyticsEvent.codeShared(channel: 'system_share'));
    }
    return null;
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final session = ref.watch(sessionControllerProvider);
    final c = widget.card;
    final petType =
        c.petType ?? (session is SessionReady ? session.me.petType : null);
    final slots = posterSlots(
      ownPet: petType,
      memberPets: c.memberPets,
      capacity: c.capacity,
    );

    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: FittedBox(
                child: Material(
                  elevation: 2,
                  clipBehavior: Clip.antiAlias,
                  borderRadius: BorderRadius.circular(12),
                  child: RepaintBoundary(
                    key: _boundary,
                    child: PosterCanvas(
                      petType: petType ?? '',
                      code: c.code,
                      memberCount: c.memberCount,
                      capacity: c.capacity,
                      others: slots.others,
                      empty: slots.empty,
                      link: _link,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : _save,
                  icon: const Icon(Icons.download),
                  label: Text(l.share_save),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _busy ? null : _share,
                  icon: const Icon(Icons.share),
                  label: Text(l.share_system),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
