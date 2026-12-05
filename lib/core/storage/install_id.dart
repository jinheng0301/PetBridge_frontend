import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petbridge/core/db/uuid_v7.dart';
import 'package:petbridge/core/storage/prefs_store.dart';

/// This installation's id: made once, kept across logouts (frontend TRD
/// 15.1). The backend uses it to stop pushes to this phone on logout.
final installIdProvider = FutureProvider<String>((ref) async {
  final prefs = ref.watch(prefsStoreProvider);
  final stored = await prefs.installId();
  if (stored != null && stored.isNotEmpty) return stored;
  final id = newClientMsgId();
  await prefs.setInstallId(id);
  return id;
});
