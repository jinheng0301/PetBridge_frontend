import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/features/widget/domain/widget_art.dart';

const _dir = 'android/app/src/main/res/drawable-nodpi';

void main() {
  test('every pet has two images', () {
    expect(widgetPetTypes, hasLength(17));
    for (final type in widgetPetTypes) {
      for (final awake in [true, false]) {
        final name = widgetPetImage(type, awake: awake);
        expect(File('$_dir/$name.png').existsSync(), isTrue, reason: name);
      }
    }
    for (final name in [
      widgetRugImage,
      widgetSkyDayImage,
      widgetSkyNightImage,
    ]) {
      expect(File('$_dir/$name.png').existsSync(), isTrue, reason: name);
    }
  });

  test('unknown pet uses default', () {
    expect(widgetPetImage('nope', awake: true), 'pet_default_awake');
    expect(widgetPetImage(null, awake: false), 'pet_default_sleep');
    expect(widgetPetImage('thinker_owl', awake: true), 'pet_thinker_owl_awake');
  });
}
