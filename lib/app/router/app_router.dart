import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/auth/presentation/come_back_page.dart';
import 'package:petbridge/features/auth/presentation/login_page.dart';
import 'package:petbridge/features/auth/presentation/splash_page.dart';
import 'package:petbridge/features/chat/presentation/chat_tab.dart';
import 'package:petbridge/features/chat/presentation/dm_page.dart';
import 'package:petbridge/features/chat/presentation/notice_page.dart';
import 'package:petbridge/features/chat/presentation/replies_page.dart';
import 'package:petbridge/features/home/presentation/home_shell.dart';
import 'package:petbridge/features/home/presentation/me_tab.dart';
import 'package:petbridge/features/inbox/presentation/inbox_page.dart';
import 'package:petbridge/features/invite/presentation/bag_tab.dart';
import 'package:petbridge/features/invite/presentation/join_page.dart';
import 'package:petbridge/features/invite/presentation/share_page.dart';
import 'package:petbridge/features/onboarding/presentation/pages/lang_page.dart';
import 'package:petbridge/features/onboarding/presentation/pages/mbti_page.dart';
import 'package:petbridge/features/onboarding/presentation/pages/profile_page.dart';
import 'package:petbridge/features/onboarding/presentation/pages/quiz_page.dart';
import 'package:petbridge/features/onboarding/presentation/pages/quiz_result_page.dart';
import 'package:petbridge/features/onboarding/presentation/pages/reveal_page.dart';
import 'package:petbridge/features/onboarding/presentation/pages/too_young_page.dart';
import 'package:petbridge/features/room/presentation/decor/decor_page.dart';
import 'package:petbridge/features/room/presentation/room_manage_page.dart';
import 'package:petbridge/features/room/presentation/room_tab.dart';
import 'package:petbridge/features/safety/presentation/report_page.dart';
import 'package:petbridge/features/settings/presentation/blocked_list_page.dart';
import 'package:petbridge/features/settings/presentation/native_language_page.dart';
import 'package:petbridge/features/settings/presentation/settings_page.dart';

/// The app's router. Its redirect reads only the [Session]; every session
/// change re-runs it.
final routerProvider = Provider<GoRouter>((ref) {
  final session = ValueNotifier<Session>(ref.read(sessionControllerProvider));
  ref.listen(sessionControllerProvider, (_, next) => session.value = next);

  GoRoute page(String path, Widget child) =>
      GoRoute(path: path, builder: (_, _) => child);

  StatefulShellBranch tab(String path, Widget child) =>
      StatefulShellBranch(routes: [page(path, child)]);

  final router = GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: session,
    redirect: (_, state) => redirectFor(session.value, state.uri.path),
    routes: [
      page(Routes.splash, const SplashPage()),
      page(Routes.login, const LoginPage()),
      page(Routes.comeBack, const ComeBackPage()),
      page(Routes.settings, const SettingsPage()),
      page(Routes.blocks, const BlockedListPage()),
      page(Routes.nativeLanguage, const NativeLanguagePage()),
      page(Routes.onbLang, const LangPage()),
      page(Routes.onbMbti, const MbtiPage()),
      page(Routes.onbQuiz, const QuizPage()),
      page(Routes.onbQuizResult, const QuizResultPage()),
      page(Routes.onbReveal, const RevealPage()),
      page(Routes.onbProfile, const ProfilePage()),
      page(Routes.onbTooYoung, const TooYoungPage()),
      GoRoute(
        path: Routes.report,
        builder: (_, s) => ReportPage(
          targetUserId: s.uri.queryParameters['target'] ?? '',
          roomId: s.uri.queryParameters['room'] ?? '',
          messageId: s.uri.queryParameters['message'],
        ),
      ),
      GoRoute(
        path: Routes.join,
        builder: (_, state) =>
            JoinPage(initialCode: state.uri.queryParameters['code']),
      ),
      GoRoute(
        path: '${Routes.share}/:code',
        builder: (_, state) => SharePage(code: state.pathParameters['code']!),
      ),
      GoRoute(
        path: Routes.roomManage,
        builder: (_, state) =>
            RoomManagePage(roomId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: Routes.decor,
        builder: (_, state) => DecorPage(roomId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: Routes.roomNotice,
        builder: (_, state) => NoticePage(roomId: state.pathParameters['id']!),
      ),
      GoRoute(path: Routes.inbox, builder: (_, _) => const InboxPage()),
      GoRoute(
        path: Routes.noticeReplies,
        builder: (_, state) => RepliesPage(
          roomId: state.pathParameters['id']!,
          noticeId: state.pathParameters['messageId']!,
        ),
      ),
      GoRoute(
        path: Routes.roomDm,
        builder: (_, state) => DmPage(
          roomId: state.pathParameters['id']!,
          peerId: state.pathParameters['userId']!,
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => HomeShell(shell: shell),
        branches: [
          tab(Routes.home, const RoomTab()),
          tab(Routes.homeChat, const ChatTab()),
          tab(Routes.homeBag, const BagTab()),
          tab(Routes.homeMe, const MeTab()),
        ],
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    session.dispose();
  });
  return router;
});
