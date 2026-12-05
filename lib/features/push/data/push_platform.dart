import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

/// Whether the system lets this app show notifications.
enum PushPermission {
  granted,
  denied,

  /// Denied and the system will not ask again: only system settings help.
  permanentlyDenied,
}

/// A tapped notification's payload (backend TRD 7.7:
/// `data = {type, room_id, peer_id?}`).
class PushTap {
  const new({required this.type, this.roomId, this.peerId});

  /// `null` when [data] carries no `type`.
  static PushTap? fromData(Map<String, dynamic> data) {
    final type = data['type'];
    if (type is! String || type.isEmpty) return null;
    final room = data['room_id'];
    final peer = data['peer_id'];
    return PushTap(
      type: type,
      roomId: room is String && room.isNotEmpty ? room : null,
      peerId: peer is String && peer.isNotEmpty ? peer : null,
    );
  }

  final String type;
  final String? roomId;
  final String? peerId;
}

/// The id of the one notification channel every push uses.
const pushChannelId = 'messages';

/// Everything about pushes that needs the platform. Tests use a fake.
///
/// Messages that arrive while the app is in front are not exposed: the
/// backend does not send them then, and a race is ignored (TRD 15.1).
abstract interface class PushPlatform {
  /// Starts Firebase and creates the [pushChannelId] channel named
  /// [channelName]. Safe to call more than once.
  Future<void> init({required String channelName});

  Future<PushPermission> permission();

  /// Shows the system prompt where the system still allows it.
  Future<PushPermission> requestPermission();

  /// Opens this app's page in the system settings.
  Future<void> openSystemSettings();

  /// The FCM token, or `null` when there is none (yet).
  Future<String?> token();

  Stream<String> get tokenRefreshes;

  /// The notification that launched the app, if any.
  Future<PushTap?> initialTap();

  /// Notifications tapped while the app was in the background.
  Stream<PushTap> get taps;
}

class FirebasePushPlatform implements PushPlatform {
  Future<void>? _init;

  @override
  Future<void> init({required String channelName}) =>
      _init ??= _start(channelName);

  Future<void> _start(String channelName) async {
    await Firebase.initializeApp();
    await FlutterLocalNotificationsPlugin()
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(
          AndroidNotificationChannel(
            pushChannelId,
            channelName,
            importance: Importance.high,
          ),
        );
  }

  Future<void> _ready() => _init ?? Future.value();

  static PushPermission _map(PermissionStatus s) => switch (s) {
    PermissionStatus.granted ||
    PermissionStatus.limited ||
    PermissionStatus.provisional => PushPermission.granted,
    PermissionStatus.permanentlyDenied => PushPermission.permanentlyDenied,
    _ => PushPermission.denied,
  };

  @override
  Future<PushPermission> permission() async =>
      _map(await Permission.notification.status);

  @override
  Future<PushPermission> requestPermission() async =>
      _map(await Permission.notification.request());

  @override
  Future<void> openSystemSettings() => openAppSettings();

  @override
  Future<String?> token() async {
    await _ready();
    try {
      // register()/onRegistered hand out a Firebase Installation ID for
      // FCM direct send; the backend (pkg/fcm, HTTP v1) needs the
      // registration token, so the deprecated calls stay on purpose.
      // ignore: deprecated_member_use
      return await FirebaseMessaging.instance.getToken();
    } on Object catch (e) {
      // No Play services, no network, or Firebase not configured.
      debugPrint('push: no token ($e)');
      return null;
    }
  }

  @override
  Stream<String> get tokenRefreshes => Stream.fromFuture(
    _ready(),
    // See token(): the registration token, not the installation id.
    // ignore: deprecated_member_use
  ).asyncExpand((_) => FirebaseMessaging.instance.onTokenRefresh);

  @override
  Future<PushTap?> initialTap() async {
    await _ready();
    final m = await FirebaseMessaging.instance.getInitialMessage();
    return m == null ? null : PushTap.fromData(m.data);
  }

  @override
  Stream<PushTap> get taps => FirebaseMessaging.onMessageOpenedApp
      .map((m) => PushTap.fromData(m.data))
      .where((t) => t != null)
      .cast<PushTap>();
}

final pushPlatformProvider = Provider<PushPlatform>(
  (ref) => FirebasePushPlatform(),
);
