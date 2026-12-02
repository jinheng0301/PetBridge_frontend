// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'export.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Export _$ExportFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'schema_version',
      'generated_at',
      'notes',
      'account',
      'rooms',
      'past_memberships',
      'invite_codes',
      'checkins',
      'blocks',
      'reports',
      'devices',
      'messages_sent',
      'messages_received',
    ],
    disallowNullValues: const [
      'schema_version',
      'generated_at',
      'notes',
      'account',
      'rooms',
      'past_memberships',
      'invite_codes',
      'checkins',
      'blocks',
      'reports',
      'devices',
      'messages_sent',
      'messages_received',
    ],
  );
  return Export(
    schemaVersion: Export._read_schemaVersion(json['schema_version']),
    generatedAt: Export._read_generatedAt(json['generated_at']),
    notes: Map<String, String>.from(json['notes'] as Map),
    account: ExportAccount.fromJson(json['account'] as Map<String, dynamic>),
    rooms: (json['rooms'] as List<dynamic>)
        .map((e) => ExportRoomsItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    pastMemberships: (json['past_memberships'] as List<dynamic>)
        .map(
          (e) => ExportPastMembershipsItem.fromJson(e as Map<String, dynamic>),
        )
        .toList(),
    inviteCodes: (json['invite_codes'] as List<dynamic>)
        .map((e) => ExportInviteCodesItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    checkins: (json['checkins'] as List<dynamic>)
        .map((e) => ExportCheckinsItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    blocks: (json['blocks'] as List<dynamic>)
        .map((e) => ExportBlocksItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    reports: (json['reports'] as List<dynamic>)
        .map((e) => ExportReportsItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    devices: (json['devices'] as List<dynamic>)
        .map((e) => ExportDevicesItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    messagesSent: (json['messages_sent'] as List<dynamic>)
        .map((e) => ExportMessagesSentItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    messagesReceived: (json['messages_received'] as List<dynamic>)
        .map(
          (e) => ExportMessagesReceivedItem.fromJson(e as Map<String, dynamic>),
        )
        .toList(),
    additionalProperties: Export._extras(json, 'additionalProperties') == null
        ? const {}
        : Export._readExtras(Export._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$ExportToJson(Export instance) => <String, dynamic>{
  'schema_version': ?Export._write_schemaVersion(instance.schemaVersion),
  'generated_at': ?Export._write_generatedAt(instance.generatedAt),
  'notes': instance.notes,
  'account': instance.account.toJson(),
  'rooms': instance.rooms.map((e) => e.toJson()).toList(),
  'past_memberships': instance.pastMemberships.map((e) => e.toJson()).toList(),
  'invite_codes': instance.inviteCodes.map((e) => e.toJson()).toList(),
  'checkins': instance.checkins.map((e) => e.toJson()).toList(),
  'blocks': instance.blocks.map((e) => e.toJson()).toList(),
  'reports': instance.reports.map((e) => e.toJson()).toList(),
  'devices': instance.devices.map((e) => e.toJson()).toList(),
  'messages_sent': instance.messagesSent.map((e) => e.toJson()).toList(),
  'messages_received': instance.messagesReceived
      .map((e) => e.toJson())
      .toList(),
};
