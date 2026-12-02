// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'widget_room.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WidgetRoom _$WidgetRoomFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['room_id', 'is_own', 'members', 'latest_letter'],
    disallowNullValues: const ['room_id', 'is_own', 'members'],
  );
  return WidgetRoom(
    roomId: json['room_id'] as String,
    isOwn: json['is_own'] as bool,
    members: (json['members'] as List<dynamic>)
        .map((e) => WidgetMember.fromJson(e as Map<String, dynamic>))
        .toList(),
    latestLetter: json['latest_letter'] == null
        ? null
        : WidgetRoomLatestLetter.fromJson(
            json['latest_letter'] as Map<String, dynamic>,
          ),
    additionalProperties:
        WidgetRoom._extras(json, 'additionalProperties') == null
        ? const {}
        : WidgetRoom._readExtras(
            WidgetRoom._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$WidgetRoomToJson(WidgetRoom instance) =>
    <String, dynamic>{
      'room_id': instance.roomId,
      'is_own': instance.isOwn,
      'members': instance.members.map((e) => e.toJson()).toList(),
      'latest_letter': instance.latestLetter?.toJson(),
    };
