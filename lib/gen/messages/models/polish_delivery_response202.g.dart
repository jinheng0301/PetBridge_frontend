// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'polish_delivery_response202.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PolishDeliveryResponse202 _$PolishDeliveryResponse202FromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['data'],
    disallowNullValues: const ['data'],
  );
  return PolishDeliveryResponse202(
    data: MessageView.fromJson(json['data'] as Map<String, dynamic>),
    additionalProperties:
        PolishDeliveryResponse202._extras(json, 'additionalProperties') == null
        ? const {}
        : PolishDeliveryResponse202._readExtras(
            PolishDeliveryResponse202._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PolishDeliveryResponse202ToJson(
  PolishDeliveryResponse202 instance,
) => <String, dynamic>{'data': instance.data.toJson()};
