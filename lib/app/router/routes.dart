import 'package:petbridge/features/auth/application/session.dart';

abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';
  static const comeBack = '/come-back';

  static const onbLang = '/onboarding/lang';
  static const onbMbti = '/onboarding/mbti';
  static const onbQuiz = '/onboarding/quiz';
  static const onbQuizResult = '/onboarding/quiz/result';
  static const onbReveal = '/onboarding/reveal';
  static const onbProfile = '/onboarding/profile';
  static const onbTooYoung = '/onboarding/too-young';

  static const home = '/home';
  static const homeChat = '/home/chat';
  static const homeBag = '/home/bag';
  static const homeMe = '/home/me';
  static const settings = '/home/me/settings';
  static const blocks = '/home/me/blocks';
  static const nativeLanguage = '/home/me/native-language';

  static const join = '/join';
  static const share = '/share';
  static const report = '/report';
  static const inbox = '/inbox';

  static const roomManage = '/room/:id/manage';
  static const roomNotice = '/room/:id/notice';
  static const noticeReplies = '/room/:id/notice/:messageId/replies';
  static const roomDm = '/room/:id/dm/:userId';
  static const decor = '/room/:id/decor';

  static String roomManagePath(String id) => '/room/$id/manage';

  static String noticePath(String id) => '/room/$id/notice';

  static String noticeRepliesPath(String id, String messageId) =>
      '/room/$id/notice/$messageId/replies';

  static String decorPath(String id) => '/room/$id/decor';

  static String dmPath(String id, String userId) => '/room/$id/dm/$userId';

  static String sharePath(String code) => '$share/$code';

  /// The report page for [target] in [room], about [message] if given.
  static String reportPath({
    required String target,
    required String room,
    String? message,
  }) => Uri(
    path: report,
    queryParameters: {'target': target, 'room': room, 'message': ?message},
  ).toString();
}

/// Where [s] sends a user who is at [location], or `null` to stay.
String? redirectFor(Session s, String location) {
  String? only(bool allowed, String target) => allowed ? null : target;
  return switch (s) {
    SessionUnknown() => only(location == Routes.splash, Routes.splash),
    SessionUnauthenticated() => only(location == Routes.login, Routes.login),
    SessionPendingDeletion() => only(
      location == Routes.comeBack,
      Routes.comeBack,
    ),
    SessionNeedsOnboarding() => only(
      location.startsWith('/onboarding/'),
      Routes.onbLang,
    ),
    SessionReady() => only(
      location == Routes.home ||
          location.startsWith('${Routes.home}/') ||
          location == Routes.join ||
          location == Routes.report ||
          location == Routes.inbox ||
          location.startsWith('/room/') ||
          location.startsWith('${Routes.share}/'),
      Routes.home,
    ),
  };
}
