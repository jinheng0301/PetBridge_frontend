// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'export_invite_codes_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExportInviteCodesItem _$ExportInviteCodesItemFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'code',
      'source',
      'status',
      'issued_at',
      'expires_at',
      'used',
    ],
    disallowNullValues: const [
      'code',
      'source',
      'status',
      'issued_at',
      'expires_at',
      'used',
    ],
  );
  return ExportInviteCodesItem(
    code: json['code'] as String,
    source: json['source'] as String,
    status: json['status'] as String,
    issuedAt: ExportInviteCodesItem._read_issuedAt(json['issued_at']),
    expiresAt: ExportInviteCodesItem._read_expiresAt(json['expires_at']),
    used: json['used'] as bool,
    additionalProperties:
        ExportInviteCodesItem._extras(json, 'additionalProperties') == null
        ? const {}
        : ExportInviteCodesItem._readExtras(
            ExportInviteCodesItem._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ExportInviteCodesItemToJson(
  ExportInviteCodesItem instance,
) => <String, dynamic>{
  'code': instance.code,
  'source': instance.source,
  'status': instance.status,
  'issued_at': ?ExportInviteCodesItem._write_issuedAt(instance.issuedAt),
  'expires_at': ?ExportInviteCodesItem._write_expiresAt(instance.expiresAt),
  'used': instance.used,
};
