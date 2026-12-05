import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/network/dio_client.dart';
import 'package:petbridge/gen/pet_bridge_api.dart';

/// `PUT /devices/current` (backend TRD 7.7).
abstract interface class DeviceRepository {
  /// Throws [AppFailure] when the request fails.
  Future<void> register(DeviceRegistration body);
}

class ApiDeviceRepository implements DeviceRepository {
  new(this._api);

  final PetBridgeApi _api;

  @override
  Future<void> register(DeviceRegistration body) async {
    try {
      await _api.devices.registerDevice(body: body);
    } on Object catch (e) {
      throw AppFailure.from(e);
    }
  }
}

final deviceRepositoryProvider = Provider<DeviceRepository>(
  (ref) => ApiDeviceRepository(PetBridgeApi(ref.watch(dioProvider))),
);
