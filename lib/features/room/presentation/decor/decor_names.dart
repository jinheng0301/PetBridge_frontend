import 'package:petbridge/core/l10n/app_localizations.dart';

/// A decoration's display name; names live only in the app (TRD 11.5).
String decorName(AppLocalizations l, String itemId) => switch (itemId) {
  'wall_clock' => l.decor_name_wall_clock,
  'picture_frame' => l.decor_name_picture_frame,
  'floor_lamp' => l.decor_name_floor_lamp,
  'string_lights' => l.decor_name_string_lights,
  'potted_tree' => l.decor_name_potted_tree,
  'wall_map' => l.decor_name_wall_map,
  'woven_basket' => l.decor_name_woven_basket,
  'bookshelf' => l.decor_name_bookshelf,
  'mailbox' => l.decor_name_mailbox,
  'yarn_ball' => l.decor_name_yarn_ball,
  'record_player' => l.decor_name_record_player,
  'wind_chime' => l.decor_name_wind_chime,
  _ => itemId,
};
