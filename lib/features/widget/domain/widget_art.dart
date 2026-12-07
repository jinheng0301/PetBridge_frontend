import 'package:petbridge/features/pet/presentation/pet_spec.dart';

/// Every pet the widget has art for: the 16 pets plus `default`, the look
/// of an unknown or missing pet type (`fallbackPetSpec`).
final List<String> widgetPetTypes = [...petSpecs.keys, 'default'];

/// The Android drawable name of [petType]'s widget art, awake or asleep.
String widgetPetImage(String? petType, {required bool awake}) {
  final type = petType != null && petSpecs.containsKey(petType)
      ? petType
      : 'default';
  return 'pet_${type}_${awake ? 'awake' : 'sleep'}';
}

/// The Android drawable name of the widget's rug.
const widgetRugImage = 'widget_rug';

/// The Android drawable names of the widget's backgrounds (spec 11).
const widgetSkyDayImage = 'widget_sky_day';
const widgetSkyNightImage = 'widget_sky_night';
