// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportResult _$ReportResultFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'created_at'],
    disallowNullValues: const ['id', 'created_at'],
  );
  return ReportResult(
    id: json['id'] as String,
    createdAt: ReportResult._read_createdAt(json['created_at']),
    additionalProperties:
        ReportResult._extras(json, 'additionalProperties') == null
        ? const {}
        : ReportResult._readExtras(
            ReportResult._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ReportResultToJson(ReportResult instance) =>
    <String, dynamic>{
      'id': instance.id,
      'created_at': ?ReportResult._write_createdAt(instance.createdAt),
    };
