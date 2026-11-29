// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_user_response201.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportUserResponse201 _$ReportUserResponse201FromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['data'],
    disallowNullValues: const ['data'],
  );
  return ReportUserResponse201(
    data: ReportResult.fromJson(json['data'] as Map<String, dynamic>),
    additionalProperties:
        ReportUserResponse201._extras(json, 'additionalProperties') == null
        ? const {}
        : ReportUserResponse201._readExtras(
            ReportUserResponse201._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ReportUserResponse201ToJson(
  ReportUserResponse201 instance,
) => <String, dynamic>{'data': instance.data.toJson()};
