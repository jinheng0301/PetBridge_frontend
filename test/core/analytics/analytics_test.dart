import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:petbridge/core/analytics/analytics.dart';

import '../../helpers/fake_analytics.dart';
import '../../helpers/fakes.dart';

class _ThrowingSink implements AnalyticsSink {
  @override
  Future<void> log(String name, Map<String, Object> params) =>
      Future.error(StateError('sdk'));

  @override
  Future<void> setEnabled(bool on) => throw StateError('sdk');

  @override
  Future<void> setUserProperty(String name, String? value) =>
      throw StateError('sdk');
}

void main() {
  test('off: nothing reaches the sink', () async {
    final sink = RecordingAnalyticsSink();
    Analytics(sink, enabled: false).log(const AnalyticsEvent.checkinDone());
    await pumpEventQueue();

    expect(sink.logged, isEmpty);
  });

  test('turning it off stops events and tells the SDK', () async {
    final sink = RecordingAnalyticsSink();
    final a = Analytics(sink, enabled: true)
      ..log(const AnalyticsEvent.checkinDone());
    await a.setEnabled(false);
    a.log(const AnalyticsEvent.originalViewed());
    await pumpEventQueue();

    expect(sink.logged.map((e) => e.$1), ['checkin_done']);
    expect(sink.enabledCalls, [false]);
  });

  test('an SDK error never reaches the caller', () async {
    final a = Analytics(_ThrowingSink(), enabled: true)
      ..log(const AnalyticsEvent.checkinDone())
      ..setUserProperty('env', 'dev');
    await a.setEnabled(false);
    await pumpEventQueue();
  });

  test('startup reads the stored switch before anything is logged', () async {
    final prefs = stubPrefs();
    await prefs.setAnalyticsEnabled(false);
    final sink = RecordingAnalyticsSink();

    final a = await createAnalytics(prefs, sink, env: 'dev');
    a.log(const AnalyticsEvent.checkinDone());
    await pumpEventQueue();

    expect(a.enabled, isFalse);
    expect(sink.logged, isEmpty);
    expect(sink.enabledCalls, [false]);
    expect(sink.userProperties['env'], 'dev');
  });

  test('startup defaults to on', () async {
    final a = await createAnalytics(
      stubPrefs(),
      RecordingAnalyticsSink(),
      env: 'prod',
    );
    expect(a.enabled, isTrue);
  });

  test('a prefs failure keeps the default', () async {
    final prefs = MockPrefsStore();
    when(prefs.analyticsEnabled).thenThrow(StateError('disk'));

    final a = await createAnalytics(prefs, RecordingAnalyticsSink(), env: 'x');
    expect(a.enabled, isTrue);
  });

  test('event names and parameters match the spec table', () {
    final cases = <AnalyticsEvent, (String, Map<String, Object>)>{
      AnalyticsEvent.signupComplete(method: 'google'): (
        'signup_complete',
        {'method': 'google'},
      ),
      AnalyticsEvent.mbtiSelected(via: 'quiz'): (
        'mbti_selected',
        {'via': 'quiz'},
      ),
      const AnalyticsEvent.quizStarted(): ('quiz_started', {}),
      AnalyticsEvent.codeIssued(source: 'self'): (
        'code_issued',
        {'source': 'self'},
      ),
      AnalyticsEvent.codeShared(channel: 'system_share'): (
        'code_shared',
        {'channel': 'system_share'},
      ),
      const AnalyticsEvent.codeEnteredSuccess(): ('code_entered_success', {}),
      AnalyticsEvent.codeEnteredFail(reason: 'CODE_INVALID'): (
        'code_entered_fail',
        {'reason': 'CODE_INVALID'},
      ),
      AnalyticsEvent.roomJoined(via: 'code'): ('room_joined', {'via': 'code'}),
      AnalyticsEvent.messageSent(kind: 'dm', polished: true, phrase: false): (
        'message_sent',
        {'kind': 'dm', 'polished': true, 'phrase': false},
      ),
      AnalyticsEvent.polishToggled(on: true): ('polish_toggled', {'on': true}),
      const AnalyticsEvent.originalViewed(): ('original_viewed', {}),
      AnalyticsEvent.petTapped(own: false): ('pet_tapped', {'own': false}),
      const AnalyticsEvent.checkinDone(): ('checkin_done', {}),
      const AnalyticsEvent.widgetAdded(): ('widget_added', {}),
      AnalyticsEvent.pushPermissionResult(granted: true): (
        'push_permission_result',
        {'granted': true},
      ),
      AnalyticsEvent.reportSubmitted(target: 'message', reason: 'spam'): (
        'report_submitted',
        {'target': 'message', 'reason': 'spam'},
      ),
    };
    expect(cases, hasLength(16));
    for (final MapEntry(key: e, value: (name, params)) in cases.entries) {
      expect(e.name, name);
      expect(e.params, params, reason: name);
    }
  });
}
