import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/app/crash_user_sync.dart';
import 'package:petbridge/core/monitoring/crash_reporter.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';

import '../helpers/fake_crash_reporter.dart';

class _User extends Notifier<String?> {
  @override
  String? build() => null;

  String? get id => state;

  set id(String? id) => state = id;
}

final _user = NotifierProvider<_User, String?>(_User.new);

void main() {
  test('follows the ready user: set on sign-in, cleared on sign-out', () {
    final reporter = FakeCrashReporter();
    final c = ProviderContainer(
      overrides: [
        crashReporterProvider.overrideWithValue(reporter),
        readyUserIdProvider.overrideWith((ref) => ref.watch(_user)),
      ],
    );
    addTearDown(c.dispose);

    c.listen(crashUserSyncProvider, (_, _) {});
    c.read(_user.notifier).id = 'u1';
    c.read(crashUserSyncProvider);
    c.read(_user.notifier).id = null;
    c.read(crashUserSyncProvider);

    expect(reporter.users, [null, 'u1', null]);
  });
}
