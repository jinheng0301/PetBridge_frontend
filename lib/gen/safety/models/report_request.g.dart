// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportRequest _$ReportRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['target_user_id', 'room_id', 'reason'],
    disallowNullValues: const [
      'target_user_id',
      'room_id',
      'message_id',
      'reason',
      'note',
    ],
  );
  return ReportRequest(
    targetUserId: json['target_user_id'] as String,
    roomId: json['room_id'] as String,
    messageId: json['message_id'] as String?,
    reason: ReportRequest._read_reason(json['reason']),
    note: json['note'] as String?,
    additionalProperties:
        ReportRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : ReportRequest._readExtras(
            ReportRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ReportRequestToJson(ReportRequest instance) =>
    <String, dynamic>{
      'target_user_id': instance.targetUserId,
      'room_id': instance.roomId,
      'message_id': ?instance.messageId,
      'reason': ?ReportRequest._write_reason(instance.reason),
      'note': ?instance.note,
    };
