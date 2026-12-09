import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/app/bootstrap.dart';

void main() {
  test(
    'a failed version read falls back instead of stopping startup',
    () async {
      expect(
        await readAppVersion(() async => throw StateError('no plugin')),
        '1.0.0',
      );
      expect(await readAppVersion(() async => '1.4.2'), '1.4.2');
    },
  );
}
