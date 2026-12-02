// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'deletion_state.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeletionState _$DeletionStateFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['account_state', 'delete_after'],
    disallowNullValues: const ['account_state', 'delete_after'],
  );
  return DeletionState(
    accountState: DeletionState._read_accountState(json['account_state']),
    deleteAfter: DeletionState._read_deleteAfter(json['delete_after']),
    additionalProperties:
        DeletionState._extras(json, 'additionalProperties') == null
        ? const {}
        : DeletionState._readExtras(
            DeletionState._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$DeletionStateToJson(
  DeletionState instance,
) => <String, dynamic>{
  'account_state': ?DeletionState._write_accountState(instance.accountState),
  'delete_after': ?DeletionState._write_deleteAfter(instance.deleteAfter),
};
