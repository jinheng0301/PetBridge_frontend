// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'list_reactions_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ListReactionsResponse200 _$ListReactionsResponse200FromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['data'],
    disallowNullValues: const ['data'],
  );
  return ListReactionsResponse200(
    data: (json['data'] as Map<String, dynamic>).map(
      (k, e) => MapEntry(
        k,
        (e as List<dynamic>)
            .map((e) => ReactionCount.fromJson(e as Map<String, dynamic>))
            .toList(),
      ),
    ),
    additionalProperties:
        ListReactionsResponse200._extras(json, 'additionalProperties') == null
        ? const {}
        : ListReactionsResponse200._readExtras(
            ListReactionsResponse200._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ListReactionsResponse200ToJson(
  ListReactionsResponse200 instance,
) => <String, dynamic>{
  'data': instance.data.map(
    (k, e) => MapEntry(k, e.map((e) => e.toJson()).toList()),
  ),
};
