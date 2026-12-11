// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reaction_count.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReactionCount _$ReactionCountFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['emoji', 'count', 'mine'],
    disallowNullValues: const ['emoji', 'count', 'mine'],
  );
  return ReactionCount(
    emoji: ReactionCount._read_emoji(json['emoji']),
    count: ReactionCount._read_count(json['count']),
    mine: json['mine'] as bool,
    additionalProperties:
        ReactionCount._extras(json, 'additionalProperties') == null
        ? const {}
        : ReactionCount._readExtras(
            ReactionCount._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ReactionCountToJson(ReactionCount instance) =>
    <String, dynamic>{
      'emoji': ?ReactionCount._write_emoji(instance.emoji),
      'count': ?ReactionCount._write_count(instance.count),
      'mine': instance.mine,
    };
