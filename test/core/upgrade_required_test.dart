import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/core/upgrade_required.dart';

void main() {
  test('starts false and only ever turns true', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);

    expect(c.read(upgradeRequiredProvider), isFalse);
    c.read(upgradeRequiredProvider.notifier).trigger();
    expect(c.read(upgradeRequiredProvider), isTrue);
    c.read(upgradeRequiredProvider.notifier).trigger();
    expect(c.read(upgradeRequiredProvider), isTrue);
  });
}
