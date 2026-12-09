import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether this app version is too old for the server (REST 426 or the
/// socket's hello). Once true it stays true until the process ends: the force
/// update screen cannot be dismissed (F6 spec 6.1).
class UpgradeRequired extends Notifier<bool> {
  @override
  bool build() => false;

  void trigger() => state = true;
}

final upgradeRequiredProvider = NotifierProvider<UpgradeRequired, bool>(
  UpgradeRequired.new,
);
