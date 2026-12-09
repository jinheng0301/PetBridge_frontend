import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/analytics/analytics.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';

/// The "polish" switch before the input field (spec 6.10): whether the next
/// text is sent for polishing. Off when the input is.
class PolishToggle extends ConsumerWidget {
  const new({
    required this.value,
    required this.enabled,
    required this.onChanged,
    super.key,
  });

  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsetsDirectional.only(end: 4),
    child: FilterChip(
      label: Text(AppLocalizations.of(context).chat_polish_toggle),
      avatar: const Icon(Icons.auto_awesome, size: 18),
      showCheckmark: false,
      selected: value,
      onSelected: enabled
          ? (on) {
              ref
                  .read(analyticsProvider)
                  .log(AnalyticsEvent.polishToggled(on: on));
              onChanged(on);
            }
          : null,
    ),
  );
}
