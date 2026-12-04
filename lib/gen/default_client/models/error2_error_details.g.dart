// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'error2_error_details.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Error2ErrorDetails _$Error2ErrorDetailsFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const [
      'fields',
      'room_id',
      'delete_after',
      'next_change_at',
      'retry_after_seconds',
      'reason',
    ],
  );
  return Error2ErrorDetails(
    fields: (json['fields'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    roomId: json['room_id'] as String?,
    deleteAfter: Error2ErrorDetails._read_deleteAfter(json['delete_after']),
    nextChangeAt: Error2ErrorDetails._read_nextChangeAt(json['next_change_at']),
    retryAfterSeconds: Error2ErrorDetails._read_retryAfterSeconds(
      json['retry_after_seconds'],
    ),
    reason: json['reason'] as String?,
    additionalProperties:
        Error2ErrorDetails._extras(json, 'additionalProperties') == null
        ? const {}
        : Error2ErrorDetails._readExtras(
            Error2ErrorDetails._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$Error2ErrorDetailsToJson(
  Error2ErrorDetails instance,
) => <String, dynamic>{
  'fields': ?instance.fields,
  'room_id': ?instance.roomId,
  'delete_after': ?Error2ErrorDetails._write_deleteAfter(instance.deleteAfter),
  'next_change_at': ?Error2ErrorDetails._write_nextChangeAt(
    instance.nextChangeAt,
  ),
  'retry_after_seconds': ?Error2ErrorDetails._write_retryAfterSeconds(
    instance.retryAfterSeconds,
  ),
  'reason': ?instance.reason,
};
