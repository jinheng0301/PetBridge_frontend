// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'export_reports_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExportReportsItem _$ExportReportsItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['created_at', 'reason', 'status'],
    disallowNullValues: const ['created_at', 'reason', 'status'],
  );
  return ExportReportsItem(
    createdAt: ExportReportsItem._read_createdAt(json['created_at']),
    reason: json['reason'] as String,
    note: json['note'] as String?,
    status: json['status'] as String,
    additionalProperties:
        ExportReportsItem._extras(json, 'additionalProperties') == null
        ? const {}
        : ExportReportsItem._readExtras(
            ExportReportsItem._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ExportReportsItemToJson(ExportReportsItem instance) =>
    <String, dynamic>{
      'created_at': ?ExportReportsItem._write_createdAt(instance.createdAt),
      'reason': instance.reason,
      'note': ?instance.note,
      'status': instance.status,
    };
