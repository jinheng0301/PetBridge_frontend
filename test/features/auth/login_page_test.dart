import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/platform/open_link.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/auth/presentation/consent_line.dart';
import 'package:petbridge/features/auth/presentation/login_page.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeSessionController session;

  setUp(() => session = FakeSessionController(const SessionUnauthenticated()));

  Future<void> pump(
    WidgetTester tester, {
    bool devLoginEnabled = true,
    bool appleEnabled = false,
  }) => pumpLocalized(
    tester,
    LoginPage(devLoginEnabled: devLoginEnabled, appleEnabled: appleEnabled),
    overrides: [sessionControllerProvider.overrideWith(() => session)],
  );

  testWidgets('dev login hidden when DEV_LOGIN false', (tester) async {
    await pump(tester, devLoginEnabled: false);
    expect(find.text(en.login_dev_title), findsNothing);
    expect(find.text(en.login_google), findsOneWidget);
  });

  testWidgets('dev login sends the default email', (tester) async {
    await pump(tester);
    expect(find.text('dev-a@local'), findsOneWidget);
    await tester.tap(find.text(en.login_dev_submit));
    await tester.pumpAndSettle();
    expect(session.calls, ['dev:dev-a@local']);
  });

  testWidgets('apple button shows coming-soon snackbar when disabled', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text(en.login_apple));
    await tester.pump();
    expect(find.text(en.login_apple_coming_soon), findsOneWidget);
    expect(session.calls, isEmpty);
  });

  testWidgets('PROVIDER_NOT_CONFIGURED shows localized text, not server '
      'message', (tester) async {
    session.loginError = const AppFailure(
      'PROVIDER_NOT_CONFIGURED',
      status: 501,
      details: {'message': 'google verifier not configured'},
    );
    await pump(tester);

    await tester.tap(find.text(en.login_google));
    await tester.pumpAndSettle();

    expect(find.text(en.err_PROVIDER_NOT_CONFIGURED), findsOneWidget);
    expect(find.textContaining('verifier'), findsNothing);
  });

  group('sign-out notices', () {
    for (final (notice, text) in [
      (SignOutNotice.pendingDeletion, en.account_deleted_notice),
      (SignOutNotice.deletionRequested, en.account_deleted_notice),
      (SignOutNotice.accountGone, en.account_gone_notice),
      (SignOutNotice.accountErased, en.account_erased_notice),
    ]) {
      testWidgets('$notice shows its text once', (tester) async {
        session = FakeSessionController(SessionUnauthenticated(notice: notice));
        await pump(tester);

        expect(find.text(text), findsOneWidget);

        // A rebuild does not show it again.
        await tester.pump(const Duration(seconds: 10));
        await tester.pumpAndSettle();
        await tester.tap(find.text(en.login_apple));
        await tester.pumpAndSettle();
        expect(find.text(text), findsNothing);
      });
    }

    testWidgets('no notice shows nothing', (tester) async {
      await pump(tester);
      expect(find.byType(SnackBar), findsNothing);
    });
  });

  group('consent line', () {
    late List<Uri> opened;

    Future<void> pumpLine(WidgetTester tester, String terms, String privacy) {
      opened = [];
      return pumpLocalized(
        tester,
        Scaffold(
          body: ConsentLine(terms: terms, privacy: privacy),
        ),
        overrides: [
          openLinkProvider.overrideWithValue((uri) async {
            opened.add(uri);
            return true;
          }),
        ],
      );
    }

    String text(WidgetTester tester) => tester
        .widget<Text>(find.byKey(const Key('consent-line')))
        .textSpan!
        .toPlainText();

    testWidgets('both links', (tester) async {
      await pumpLine(tester, 'https://t', 'https://p');
      expect(
        text(tester),
        en.login_consent_both(en.login_terms_link, en.login_privacy_link),
      );
    });

    testWidgets('tapping the privacy link opens it', (tester) async {
      await pumpLine(tester, 'https://t', 'https://p');
      final span = tester
          .widget<Text>(find.byKey(const Key('consent-line')))
          .textSpan!;
      TextSpan? privacy;
      span.visitChildren((s) {
        if (s is TextSpan && s.text == en.login_privacy_link) privacy = s;
        return true;
      });
      (privacy!.recognizer! as TapGestureRecognizer).onTap!();
      await tester.pump();
      expect(opened, [Uri.parse('https://p')]);
    });

    testWidgets('only privacy uses the one-link sentence', (tester) async {
      await pumpLine(tester, '', 'https://p');
      expect(text(tester), en.login_consent_one(en.login_privacy_link));
    });

    testWidgets('no links renders nothing', (tester) async {
      await pumpLine(tester, '', '');
      expect(find.byKey(const Key('consent-line')), findsNothing);
    });
  });
}
