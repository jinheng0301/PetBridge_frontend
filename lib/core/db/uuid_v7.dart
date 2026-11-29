import 'dart:math';

/// When [id] (a UUIDv7) was minted, to the millisecond, in UTC.
DateTime uuidV7Time(String id) => DateTime.fromMillisecondsSinceEpoch(
  int.parse(id.substring(0, 8) + id.substring(9, 13), radix: 16),
  isUtc: true,
);

/// The lowest UUIDv7 of [t]'s millisecond: every real id minted at or after
/// [t] sorts after it.
String uuidV7Floor(DateTime t) {
  final hex = t.millisecondsSinceEpoch.toRadixString(16).padLeft(12, '0');
  return '${hex.substring(0, 8)}-${hex.substring(8)}-7000-8000-000000000000';
}

/// A fresh idempotency key: 128 random bits as 32 lowercase hex characters.
String newClientMsgId([Random? random]) {
  final source = random ?? Random.secure();
  return [
    for (var i = 0; i < 16; i++)
      source.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();
}
