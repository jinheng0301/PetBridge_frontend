import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:petbridge/app/app.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/core/analytics/analytics.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/invite/application/codes.dart';
import 'package:petbridge/features/invite/application/share_card.dart';
import 'package:petbridge/features/invite/data/invite_repository.dart';
import 'package:petbridge/features/invite/data/poster_sink.dart';
import 'package:petbridge/features/invite/presentation/share_page.dart';
import 'package:petbridge/features/invite/presentation/widgets/poster_canvas.dart';
import 'package:petbridge/features/room/data/room_repository.dart';

import '../../helpers/fake_analytics.dart';
import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/push_overrides.dart';

const me = Me(id: 'u1', onboarded: true, petType: 'happy_shiba');

ShareCard card(
  String c,
  CodeStatus status, {
  List<String> memberPets = const [
    'happy_shiba',
    'lone_leopard',
    'happy_shiba',
  ],
}) => ShareCard(
  code: c,
  status: status,
  expiresAt: DateTime.utc(2099),
  petType: 'happy_shiba',
  memberCount: 3,
  capacity: 5,
  memberPets: memberPets,
);

void main() {
  late FakeAnalytics analytics;
  setUp(() => analytics = FakeAnalytics());
  late MockInviteRepository invites;
  late MockRoomRepository rooms;
  late MockPosterSink sink;

  setUpAll(() => registerFallbackValue(Uint8List(0)));

  setUp(() {
    invites = MockInviteRepository();
    rooms = MockRoomRepository();
    sink = MockPosterSink();
    when(() => rooms.listMine()).thenAnswer((_) async => []);
    when(() => invites.listCodes()).thenAnswer((_) async => []);
    when(() => invites.shareCard('ABCD2345'))
        .thenAnswer((_) async => card('ABCD2345', CodeStatus.unused));
    when(() => invites.shareCard('USED2345'))
        .thenAnswer((_) async => card('USED2345', CodeStatus.used));
    when(() => invites.shareCard('ZZZZ2345'))
        .thenThrow(const AppFailure('CODE_NOT_FOUND', status: 404));
  });

  Future<void> pump(
    WidgetTester tester,
    String param, {
    List<Override> extra = const [],
  }) async {
    final router = GoRouter(
      initialLocation: Routes.sharePath(param),
      routes: [
        GoRoute(
          path: '${Routes.share}/:code',
          builder: (_, s) => SharePage(code: s.pathParameters['code']!),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionControllerProvider.overrideWith(
            () => FakeSessionController(const SessionReady(me)),
          ),
          roomRepositoryProvider.overrideWithValue(rooms),
          inviteRepositoryProvider.overrideWithValue(invites),
          posterSinkProvider.overrideWithValue(sink),
          analyticsProvider.overrideWithValue(analytics),
          ...extra,
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
  }

  /// Taps [label] and lets the real image capture finish.
  Future<void> tapAndCapture(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    // The capture waits for a frame (pump) and encodes in real time
    // (runAsync); alternate the two until it is done.
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  testWidgets('share page waits for the card before deciding', (tester) async {
    final gate = Completer<ShareCard>();
    when(() => invites.shareCard('ABCD2345')).thenAnswer((_) => gate.future);
    await pump(tester, 'ABCD2345');
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text(en.share_card_expired), findsNothing);

    gate.complete(card('ABCD2345', CodeStatus.unused));
    await tester.pumpAndSettle();
    expect(find.byType(PosterCanvas), findsOneWidget);
  });

  testWidgets('a code not found or no longer usable has expired', (
    tester,
  ) async {
    for (final c in ['ZZZZ2345', 'USED2345']) {
      await pump(tester, c);
      await tester.pumpAndSettle();
      expect(find.text(en.share_card_expired), findsOneWidget, reason: c);
      expect(find.byType(PosterCanvas), findsNothing, reason: c);
    }
  });

  testWidgets('the poster draws the other members and empty spots', (
    tester,
  ) async {
    await pump(tester, 'ABCD2345');
    await tester.pumpAndSettle();

    final poster = tester.widget<PosterCanvas>(find.byType(PosterCanvas));
    expect(poster.others, ['lone_leopard', 'happy_shiba']);
    expect(poster.empty, 2);
  });

  testWidgets('invalid code param shows not shareable', (tester) async {
    await pump(tester, 'abcd2345');
    await tester.pumpAndSettle();
    expect(find.text(en.share_unavailable), findsOneWidget);
  });

  testWidgets('poster shows code and room size', (tester) async {
    await pump(tester, 'ABCD2345');
    await tester.pumpAndSettle();

    expect(find.text('ABCD-2345'), findsOneWidget);
    expect(find.text(en.share_room_count_left(3, 5, 2)), findsOneWidget);
    expect(find.text(en.share_pals), findsOneWidget);
    expect(find.text(en.share_headline), findsOneWidget);
  });

  testWidgets('share passes png and text with link', (tester) async {
    when(() => sink.share(any(), any())).thenAnswer((_) async => true);
    await pump(tester, 'ABCD2345');
    await tester.pumpAndSettle();

    await tapAndCapture(tester, en.share_system);

    final captured = verify(() => sink.share(captureAny(), captureAny()))
        .captured;
    expect(captured, hasLength(2));
    final png = captured[0] as Uint8List;
    final text = captured[1] as String;
    expect(png.sublist(1, 4), 'PNG'.codeUnits);
    expect(text, contains('ABCD-2345'));
    expect(text, contains('https://petbridge.example.com/j/ABCD2345'));
    expect(analytics.events, [
      AnalyticsEvent.codeShared(channel: 'system_share'),
    ]);
  });

  testWidgets('a dismissed share sheet is not counted', (tester) async {
    when(() => sink.share(any(), any())).thenAnswer((_) async => false);
    await pump(tester, 'ABCD2345');
    await tester.pumpAndSettle();

    await tapAndCapture(tester, en.share_system);

    expect(analytics.events, isEmpty);
  });

  testWidgets('sharing asks for push', (tester) async {
    when(() => sink.share(any(), any())).thenAnswer((_) async => true);
    await pump(tester, 'ABCD2345', extra: pushOverrides());
    await tester.pumpAndSettle();
    expect(find.text(en.push_prompt_title), findsNothing);
    await tapAndCapture(tester, en.share_system);
    expect(find.text(en.push_prompt_title), findsOneWidget);
    await tester.tap(find.text(en.push_prompt_later));
    await tester.pumpAndSettle();
  });

  testWidgets('save shows saved snackbar', (tester) async {
    when(() => sink.saveToGallery(any()))
        .thenAnswer((_) async => SaveResult.saved);
    await pump(tester, 'ABCD2345');
    await tester.pumpAndSettle();

    await tapAndCapture(tester, en.share_save);

    expect(find.text(en.share_saved), findsOneWidget);
    expect(analytics.events, [AnalyticsEvent.codeShared(channel: 'save')]);
  });

  testWidgets('save denied shows permission text', (tester) async {
    when(() => sink.saveToGallery(any()))
        .thenAnswer((_) async => SaveResult.denied);
    await pump(tester, 'ABCD2345');
    await tester.pumpAndSettle();

    await tapAndCapture(tester, en.share_save);

    expect(find.text(en.share_denied), findsOneWidget);
    expect(analytics.events, isEmpty);
  });

  testWidgets('save error shows failure text', (tester) async {
    when(() => sink.saveToGallery(any())).thenThrow(Exception('disk'));
    await pump(tester, 'ABCD2345');
    await tester.pumpAndSettle();

    await tapAndCapture(tester, en.share_save);

    expect(find.text(en.share_failed), findsOneWidget);
  });

  testWidgets('load failure shows error and retry, not unavailable', (
    tester,
  ) async {
    var calls = 0;
    when(() => invites.shareCard('ABCD2345')).thenAnswer((_) async {
      if (calls++ == 0) throw const AppFailure(AppFailure.network);
      return card('ABCD2345', CodeStatus.unused);
    });
    await pump(tester, 'ABCD2345');
    await tester.pumpAndSettle();

    expect(find.text(en.err_NETWORK), findsOneWidget);
    expect(find.text(en.share_card_expired), findsNothing);

    await tester.tap(find.text(en.common_retry));
    await tester.pumpAndSettle();
    expect(find.byType(PosterCanvas), findsOneWidget);
  });
}
