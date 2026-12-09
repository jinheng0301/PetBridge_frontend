import 'package:flutter/foundation.dart' show immutable;

/// One usage event (F6 spec 6.4; TRD 19.1). Parameters never carry message
/// text, nicknames, invite codes or emails.
@immutable
final class AnalyticsEvent {
  const new _(this.name, [this.params = const {}]);

  /// Onboarding finished; [method] is `google` or `dev`.
  new signupComplete({required String method})
    : this._('signup_complete', {'method': method});

  /// [via] is `picked` (chosen from the list) or `quiz`.
  new mbtiSelected({required String via})
    : this._('mbti_selected', {'via': via});

  const new quizStarted() : this._('quiz_started');

  /// [source] is `auto` (handed out) or `self` (self-issued).
  new codeIssued({required String source})
    : this._('code_issued', {'source': source});

  /// [channel] is `save` or `system_share`.
  new codeShared({required String channel})
    : this._('code_shared', {'channel': channel});

  const new codeEnteredSuccess() : this._('code_entered_success');

  /// [reason] is the backend error code.
  new codeEnteredFail({required String reason})
    : this._('code_entered_fail', {'reason': reason});

  /// [via] is `code` (joined someone's cabin) or `own` (someone joined mine).
  new roomJoined({required String via}) : this._('room_joined', {'via': via});

  /// [kind] is `dm` or `notice`.
  new messageSent({
    required String kind,
    required bool polished,
    required bool phrase,
  }) : this._('message_sent', {
         'kind': kind,
         'polished': polished,
         'phrase': phrase,
       });

  new polishToggled({required bool on}) : this._('polish_toggled', {'on': on});

  const new originalViewed() : this._('original_viewed');

  new petTapped({required bool own}) : this._('pet_tapped', {'own': own});

  const new checkinDone() : this._('checkin_done');

  const new widgetAdded() : this._('widget_added');

  new pushPermissionResult({required bool granted})
    : this._('push_permission_result', {'granted': granted});

  /// [target] is `pet`, `message` or `user`; [reason] a report reason.
  new reportSubmitted({required String target, required String reason})
    : this._('report_submitted', {'target': target, 'reason': reason});

  final String name;

  /// Values are `String` or `bool`; the sink converts what its SDK needs.
  final Map<String, Object> params;

  @override
  bool operator ==(Object other) =>
      other is AnalyticsEvent &&
      other.name == name &&
      other.params.length == params.length &&
      params.entries.every((e) => other.params[e.key] == e.value);

  @override
  int get hashCode => Object.hash(
    name,
    Object.hashAllUnordered(params.entries.map((e) => (e.key, e.value))),
  );

  @override
  String toString() => 'AnalyticsEvent($name, $params)';
}
