// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_me_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateMeRequest _$UpdateMeRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['native_lang'],
    requiredKeys: const ['native_lang'],
    disallowNullValues: const ['native_lang'],
  );
  return UpdateMeRequest(
    nativeLang: UpdateMeRequest._read_nativeLang(json['native_lang']),
  );
}

Map<String, dynamic> _$UpdateMeRequestToJson(UpdateMeRequest instance) =>
    <String, dynamic>{
      'native_lang': ?UpdateMeRequest._write_nativeLang(instance.nativeLang),
    };
