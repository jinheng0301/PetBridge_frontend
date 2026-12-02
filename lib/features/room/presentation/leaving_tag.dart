import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/room/presentation/member_sheet.dart';

/// "leaving soon" for a member whose account waits out its deletion grace
/// period. With [separate] (after a name on the same line) it reads
/// " · leaving soon"; put it after a `Flexible` name so the name is what
/// gets cut short.
class LeavingTag extends StatelessWidget {
  const new({this.style, this.separate = true, super.key});

  /// The name's style; the tag takes its size and turns red.
  final TextStyle? style;
  final bool separate;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final base = style ?? DefaultTextStyle.of(context).style;
    return Text(
      separate ? ' · ${l.room_leaving}' : l.room_leaving,
      key: const Key('leaving-tag'),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: base.copyWith(color: roomDanger),
    );
  }
}
