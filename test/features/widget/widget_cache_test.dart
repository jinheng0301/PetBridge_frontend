import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/core/storage/prefs_store.dart';
import 'package:petbridge/features/widget/data/widget_cache.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('a 304 keeps the snapshot and etag', () async {
    final cache = PrefsWidgetCache();
    await cache.saveFetch(raw: '{}', etag: 'e1', at: DateTime(2026, 12, 7, 9));
    await cache.saveFetch(at: DateTime(2026, 12, 7, 10));
    expect(await cache.snapshotRaw(), '{}');
    expect(await cache.etag(), 'e1');
    expect(await cache.fetchedAt(), DateTime(2026, 12, 7, 10));
  });

  test('a fresh snapshot without etag drops the old one', () async {
    final cache = PrefsWidgetCache();
    await cache.saveFetch(raw: '{}', etag: 'e1', at: DateTime(2026));
    await cache.saveFetch(raw: '{"a":1}', at: DateTime(2026));
    expect(await cache.etag(), isNull);
  });

  test('titles round trip', () async {
    final cache = PrefsWidgetCache();
    await cache.saveRoomTitles({'r1': 'Sora'});
    expect(await cache.roomTitles(), {'r1': 'Sora'});
  });

  test('clear leaves the device settings alone', () async {
    final prefs = PrefsStore();
    await prefs.setWidgetPrivacy(true);
    await prefs.setUiLocale('ja');
    final cache = PrefsWidgetCache();
    await cache.saveFetch(raw: '{}', etag: 'e1', at: DateTime(2026));
    await cache.saveRoomTitles({'r1': 'Sora'});
    await cache.clear();
    expect(await cache.snapshotRaw(), isNull);
    expect(await cache.etag(), isNull);
    expect(await cache.fetchedAt(), isNull);
    expect(await cache.roomTitles(), isEmpty);
    expect(await prefs.widgetPrivacy(), isTrue);
    expect(await prefs.uiLocale(), 'ja');
  });

  test('privacy defaults off and survives logout clear', () async {
    final prefs = PrefsStore();
    expect(await prefs.widgetPrivacy(), isFalse);
    await prefs.setWidgetPrivacy(true);
    await prefs.clear();
    expect(await prefs.widgetPrivacy(), isTrue);
  });
}
