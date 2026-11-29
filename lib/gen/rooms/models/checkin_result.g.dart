// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checkin_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CheckinResult _$CheckinResultFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'already',
      'energy_gained',
      'bonus_gained',
      'checkin_expires_at',
      'energy_total',
      'next_threshold',
      'unlocked',
    ],
    disallowNullValues: const [
      'already',
      'energy_gained',
      'bonus_gained',
      'checkin_expires_at',
      'energy_total',
      'unlocked',
    ],
  );
  return CheckinResult(
    already: json['already'] as bool,
    energyGained: CheckinResult._read_energyGained(json['energy_gained']),
    bonusGained: CheckinResult._read_bonusGained(json['bonus_gained']),
    checkinExpiresAt: CheckinResult._read_checkinExpiresAt(
      json['checkin_expires_at'],
    ),
    energyTotal: CheckinResult._read_energyTotal(json['energy_total']),
    nextThreshold: CheckinResult._read_nextThreshold(json['next_threshold']),
    unlocked: (json['unlocked'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    additionalProperties:
        CheckinResult._extras(json, 'additionalProperties') == null
        ? const {}
        : CheckinResult._readExtras(
            CheckinResult._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CheckinResultToJson(
  CheckinResult instance,
) => <String, dynamic>{
  'already': instance.already,
  'energy_gained': ?CheckinResult._write_energyGained(instance.energyGained),
  'bonus_gained': ?CheckinResult._write_bonusGained(instance.bonusGained),
  'checkin_expires_at': ?CheckinResult._write_checkinExpiresAt(
    instance.checkinExpiresAt,
  ),
  'energy_total': ?CheckinResult._write_energyTotal(instance.energyTotal),
  'next_threshold': CheckinResult._write_nextThreshold(instance.nextThreshold),
  'unlocked': instance.unlocked,
};
