/// The decorations this app can draw, in unlock order. Names and art live
/// in the app; the server only knows the ids. Any other id is ignored: not
/// drawn, not celebrated, not listed.
const List<String> kDecorIds = [
  'wall_clock',
  'picture_frame',
  'floor_lamp',
  'string_lights',
  'potted_tree',
  'wall_map',
  'woven_basket',
  'bookshelf',
  'mailbox',
  'yarn_ball',
  'record_player',
  'wind_chime',
];

/// Drawn over the pets (front corners); the rest go behind them.
const Set<String> kForegroundDecor = {'woven_basket', 'yarn_ball'};

bool isKnownDecor(String id) => kDecorIds.contains(id);
