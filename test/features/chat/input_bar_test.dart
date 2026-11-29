import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/chat/presentation/widgets/input_bar.dart';

import '../../helpers/pump_app.dart';
import 'chat_page_harness.dart' show kLocales;

void main() {
  late List<String> sent;
  late Future<void> Function(String) onSend;

  setUp(() {
    sent = [];
    onSend = (text) async => sent.add(text);
  });

  Future<void> pump(
    WidgetTester tester, {
    bool enabled = true,
    String? disabledReason,
    String initialText = '',
    ValueChanged<String>? onChanged,
  }) => pumpLocalized(
    tester,
    Scaffold(
      body: Align(
        alignment: Alignment.bottomCenter,
        child: InputBar(
          hint: 'Say something',
          enabled: enabled,
          disabledReason: disabledReason,
          initialText: initialText,
          onChanged: onChanged,
          onSend: (text) => onSend(text),
        ),
      ),
    ),
  );

  IconButton sendButton(WidgetTester tester) =>
      tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.send));

  testWidgets('counts runes and never sends on enter', (tester) async {
    await pump(tester);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.textInputAction, TextInputAction.newline);

    await tester.enterText(find.byType(TextField), '😀' * 500);
    await tester.pump();
    expect(sendButton(tester).onPressed, isNotNull);
    expect(find.text(en.chat_too_long(1)), findsNothing);

    await tester.testTextInput.receiveAction(TextInputAction.newline);
    await tester.pump();
    expect(sent, isEmpty);

    await tester.enterText(find.byType(TextField), '😀' * 501);
    await tester.pump();
    expect(find.text(en.chat_too_long(1)), findsOneWidget);
    expect(sendButton(tester).onPressed, isNull);
  });

  testWidgets('blank text cannot be sent', (tester) async {
    await pump(tester);
    expect(sendButton(tester).onPressed, isNull);

    await tester.enterText(find.byType(TextField), '  \n ');
    await tester.pump();
    expect(sendButton(tester).onPressed, isNull);
  });

  testWidgets('trims and clears after send', (tester) async {
    final changes = <String>[];
    await pump(tester, onChanged: changes.add);

    await tester.enterText(find.byType(TextField), '  hi there \n');
    await tester.pump();
    await tester.tap(find.byTooltip(en.chat_send));
    await tester.pump();

    expect(sent, ['hi there']);
    expect(find.text('  hi there \n'), findsNothing);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
    expect(changes.last, '');
  });

  testWidgets('clears before the send completes: no double send', (
    tester,
  ) async {
    final pending = Completer<void>();
    onSend = (text) {
      sent.add(text);
      return pending.future;
    };
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'hi');
    await tester.pump();

    await tester.tap(find.byTooltip(en.chat_send));
    await tester.pump();
    expect(sendButton(tester).onPressed, isNull);
    await tester.tap(find.byTooltip(en.chat_send));
    await tester.pump();
    expect(sent, ['hi']);

    pending.complete();
    await tester.pump();
  });

  testWidgets('a failed send puts the text back and says why', (tester) async {
    onSend = (_) async => throw const AppFailure(AppFailure.network);
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'hi');
    await tester.pump();

    await tester.tap(find.byTooltip(en.chat_send));
    await tester.pumpAndSettle();

    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'hi',
    );
    expect(find.text(en.err_NETWORK), findsOneWidget);
  });

  testWidgets('starts with the draft', (tester) async {
    await pump(tester, initialText: 'draft');
    expect(find.text('draft'), findsOneWidget);
    expect(sendButton(tester).onPressed, isNotNull);
  });

  testWidgets('disabled shows the reason instead of the field', (tester) async {
    await pump(tester, enabled: false, disabledReason: en.chat_peer_left);

    expect(find.text(en.chat_peer_left), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(sendButton(tester).onPressed, isNull);
  });

  testWidgets('the send button is labelled and big enough', (tester) async {
    await pump(tester);
    expect(find.byTooltip(en.chat_send), findsOneWidget);
    final size = tester.getSize(find.widgetWithIcon(IconButton, Icons.send));
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
  });

  testWidgets('what was typed during a failing send stays after it', (
    tester,
  ) async {
    final pending = Completer<void>();
    onSend = (_) => pending.future;
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'first');
    await tester.pump();
    await tester.tap(find.byTooltip(en.chat_send));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'second');
    await tester.pump();

    pending.completeError(const AppFailure(AppFailure.network));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'first\nsecond',
    );
  });

  testWidgets('gone before the send fails: the text goes to onChanged', (
    tester,
  ) async {
    final pending = Completer<void>();
    onSend = (_) => pending.future;
    final changes = <String>[];
    final shown = ValueNotifier(true);
    addTearDown(shown.dispose);
    await pumpLocalized(
      tester,
      Scaffold(
        body: ValueListenableBuilder(
          valueListenable: shown,
          builder: (_, show, _) => show
              ? InputBar(
                  hint: 'Say something',
                  enabled: true,
                  onChanged: changes.add,
                  onSend: (text) => onSend(text),
                )
              : const SizedBox(),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'hi');
    await tester.pump();
    await tester.tap(find.byTooltip(en.chat_send));
    await tester.pump();
    shown.value = false;
    await tester.pump();

    pending.completeError(const AppFailure(AppFailure.network));
    await tester.pumpAndSettle();
    expect(changes.last, 'hi');
    expect(find.text(en.err_NETWORK), findsOneWidget);
  });

  for (final locale in kLocales) {
    testWidgets('360 wide in $locale: over the limit and disabled fit', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(360, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final l = lookupAppLocalizations(locale);
      final enabled = ValueNotifier(true);
      addTearDown(enabled.dispose);
      await pumpLocalized(
        tester,
        locale: locale,
        Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: ValueListenableBuilder(
              valueListenable: enabled,
              builder: (_, on, _) => InputBar(
                hint: l.chat_dm_hint('Yuki'),
                enabled: on,
                disabledReason: l.chat_notice_alone,
                onSend: (text) => onSend(text),
              ),
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'a' * 600);
      await tester.pump();
      expect(find.text(l.chat_too_long(100)), findsOneWidget);
      expect(tester.takeException(), isNull);

      enabled.value = false;
      await tester.pump();
      expect(find.text(l.chat_notice_alone), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
