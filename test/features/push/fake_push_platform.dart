import 'dart:async';

import 'package:petbridge/features/push/data/push_platform.dart';

/// In-memory [PushPlatform] that records calls.
class FakePushPlatform implements PushPlatform {
  new({
    this.current = PushPermission.granted,
    this.onRequest,
    this.fcmToken = 'tok-1',
    this.initial,
  });

  PushPermission current;

  /// What [requestPermission] turns [current] into; unchanged when null.
  PushPermission? onRequest;

  String? fcmToken;
  PushTap? initial;

  final List<String> channelNames = [];
  int requests = 0;
  int settingsOpened = 0;

  final _refreshes = StreamController<String>.broadcast();
  final _taps = StreamController<PushTap>.broadcast();

  void refreshToken(String t) {
    fcmToken = t;
    _refreshes.add(t);
  }

  void tap(PushTap t) => _taps.add(t);

  @override
  Future<void> init({required String channelName}) async =>
      channelNames.add(channelName);

  @override
  Future<PushPermission> permission() async => current;

  @override
  Future<PushPermission> requestPermission() async {
    requests++;
    if (onRequest != null) current = onRequest!;
    return current;
  }

  @override
  Future<void> openSystemSettings() async => settingsOpened++;

  @override
  Future<String?> token() async => fcmToken;

  @override
  Stream<String> get tokenRefreshes => _refreshes.stream;

  @override
  Future<PushTap?> initialTap() async => initial;

  @override
  Stream<PushTap> get taps => _taps.stream;
}
