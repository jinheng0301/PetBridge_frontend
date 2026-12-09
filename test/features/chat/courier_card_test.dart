import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/app.dart';
import 'package:petbridge/core/analytics/analytics.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/presentation/widgets/courier_card.dart';
import 'package:petbridge/features/chat/presentation/widgets/message_body.dart';

import '../../helpers/fake_analytics.dart';
import '../../helpers/pump_app.dart';
import 'chat_fixtures.dart';

ChatMessage msg({
  ChatDelivery? delivery,
  String text = 'konnichiwa',
  String? nickname = 'Yuki',
  String? pet = 'clever_fox',
  MessageKind kind = MessageKind.text,
  String srcLang = 'ja',
}) {
  final base = theirs(1, delivery: delivery, nickname: nickname);
  return ChatMessage(
    id: base.id,
    conversation: base.conversation,
    senderId: base.senderId,
    senderNickname: nickname,
    senderPet: pet,
    mine: false,
    kind: kind,
    srcLang: srcLang,
    text: text,
    polishRequested: false,
    createdAt: base.createdAt,
    delivery: delivery,
  );
}

ChatDelivery done({
  String base = 'hello',
  PolishStatus polish = PolishStatus.none,
  String? polished,
}) => delivery(baseText: base, polish: polish, polishedText: polished);

Widget card(ChatMessage m, {bool deliver = false}) => Scaffold(
  body: CourierCard(message: m, name: 'Yuki', deliver: deliver),
);

void main() {
  group('availableViews', () {
    test('polished -> three', () {
      final m = msg(
        delivery: done(polish: PolishStatus.done, polished: 'Hello there'),
      );
      expect(availableViews(m), [
        CardView.polished,
        CardView.translated,
        CardView.original,
      ]);
      expect(defaultView(m), CardView.polished);
    });

    test('translation only -> two', () {
      final m = msg(delivery: done());
      expect(availableViews(m), [CardView.translated, CardView.original]);
      expect(defaultView(m), CardView.translated);
    });

    test('nothing to switch', () {
      expect(
        availableViews(msg(delivery: done(), kind: MessageKind.phrase)),
        isEmpty,
      );
      expect(availableViews(msg(delivery: done(), srcLang: 'en')), isEmpty);
      expect(availableViews(msg(delivery: done(base: 'konnichiwa'))), isEmpty);
      expect(
        availableViews(
          msg(delivery: delivery(translation: TranslationStatus.pending)),
        ),
        isEmpty,
      );
      expect(availableViews(msg()), isEmpty);
      expect(defaultView(msg()), isNull);
      expect(
        defaultView(msg(delivery: done(), srcLang: 'en')),
        CardView.original,
      );
    });

    test('a polish equal to what is already shown is not offered', () {
      // Too short to polish: the server copies the translation over.
      final same = msg(
        text: 'eat shit',
        delivery: done(base: '吃屎', polish: PolishStatus.done, polished: '吃屎'),
      );
      expect(availableViews(same), [CardView.translated, CardView.original]);
      expect(defaultView(same), CardView.translated);

      // Translation equals the original too: nothing to switch.
      final echo = msg(
        text: 'weiweiwei',
        delivery: done(
          base: 'weiweiwei',
          polish: PolishStatus.done,
          polished: 'weiweiwei',
        ),
      );
      expect(availableViews(echo), isEmpty);
      expect(defaultView(echo), CardView.translated);
      expect(viewText(echo, defaultView(echo)), 'weiweiwei');

      final sameLang = msg(
        text: 'hi',
        srcLang: 'en',
        delivery: done(base: 'hi', polish: PolishStatus.done, polished: 'hi'),
      );
      expect(availableViews(sameLang), isEmpty);
      expect(defaultView(sameLang), CardView.original);
    });

    test('same language or equal translation with polish -> two', () {
      final polished = done(polish: PolishStatus.done, polished: 'Nicer');
      expect(availableViews(msg(delivery: polished, srcLang: 'en')), [
        CardView.polished,
        CardView.original,
      ]);
      expect(
        availableViews(
          msg(
            delivery: done(
              base: 'konnichiwa',
              polish: PolishStatus.done,
              polished: 'Nicer',
            ),
          ),
        ),
        [CardView.polished, CardView.original],
      );
    });
  });

  group('CourierCard', () {
    testWidgets('pending shows original and the translating line', (
      tester,
    ) async {
      await pumpLocalized(
        tester,
        card(msg(delivery: delivery(translation: TranslationStatus.pending))),
      );
      expect(find.text('konnichiwa'), findsOneWidget);
      expect(find.text(en.chat_translating), findsOneWidget);
      expect(find.byType(SegmentedButton<CardView>), findsNothing);
    });

    testWidgets('failed has no retry control', (tester) async {
      await pumpLocalized(
        tester,
        card(msg(delivery: delivery(translation: TranslationStatus.failed))),
      );
      expect(find.text('konnichiwa'), findsOneWidget);
      expect(find.text(en.chat_translation_failed), findsOneWidget);
      expect(find.byType(InkWell), findsNothing);
      expect(find.byType(TextButton), findsNothing);
      expect(find.byType(IconButton), findsNothing);
    });

    testWidgets('done shows translation; switch to original and back', (
      tester,
    ) async {
      final analytics = FakeAnalytics();
      await pumpLocalized(
        tester,
        card(msg(delivery: done())),
        overrides: [analyticsProvider.overrideWithValue(analytics)],
      );
      expect(find.text('hello'), findsOneWidget);
      expect(find.text('konnichiwa'), findsNothing);
      await tester.tap(find.text(en.chat_view_original_lang(en.lang_name_ja)));
      await tester.pumpAndSettle();
      expect(find.text('konnichiwa'), findsOneWidget);
      await tester.tap(find.text(en.chat_view_translated));
      await tester.pumpAndSettle();
      expect(find.text('hello'), findsOneWidget);
      // Only opening the original counts.
      expect(analytics.events, [const AnalyticsEvent.originalViewed()]);
    });

    testWidgets('polished by default; pending and fallback lines', (
      tester,
    ) async {
      await pumpLocalized(
        tester,
        card(
          msg(
            delivery: done(polish: PolishStatus.done, polished: 'Hello there'),
          ),
        ),
      );
      expect(find.text('Hello there'), findsOneWidget);
      await pumpLocalized(
        tester,
        card(msg(delivery: done(polish: PolishStatus.pending))),
      );
      expect(find.text(en.chat_polishing), findsOneWidget);
      expect(find.text('hello'), findsOneWidget);
      await pumpLocalized(
        tester,
        card(msg(delivery: done(polish: PolishStatus.fallback))),
      );
      expect(find.text(en.chat_not_polished), findsOneWidget);
    });

    testWidgets('keeps the chosen view across updates', (tester) async {
      await pumpLocalized(tester, card(msg(delivery: done())));
      await tester.tap(find.text(en.chat_view_original_lang(en.lang_name_ja)));
      await tester.pumpAndSettle();
      await pumpLocalized(
        tester,
        card(
          msg(
            delivery: done(polish: PolishStatus.done, polished: 'Hello there'),
          ),
        ),
      );
      expect(find.text('konnichiwa'), findsOneWidget);
      expect(find.text(en.chat_view_polished), findsOneWidget);
    });

    testWidgets('follows the default when the user never chose', (
      tester,
    ) async {
      await pumpLocalized(tester, card(msg(delivery: done())));
      expect(find.text('hello'), findsOneWidget);
      await pumpLocalized(
        tester,
        card(
          msg(
            delivery: done(polish: PolishStatus.done, polished: 'Hello there'),
          ),
        ),
      );
      expect(find.text('Hello there'), findsOneWidget);
    });

    testWidgets('deliver plays 400ms; reduced motion and history skip it', (
      tester,
    ) async {
      await _pumpRaw(tester, msg(delivery: done()), deliver: true);
      expect(tester.binding.transientCallbackCount, greaterThan(0));
      await tester.pump(const Duration(milliseconds: 450));
      expect(tester.binding.transientCallbackCount, 0);

      await _pumpRaw(
        tester,
        msg(delivery: done()),
        deliver: true,
        reduced: true,
      );
      expect(tester.binding.transientCallbackCount, 0);

      await _pumpRaw(tester, msg(delivery: done()));
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('same language with polish can reach the original', (
      tester,
    ) async {
      await pumpLocalized(
        tester,
        card(
          msg(
            srcLang: 'en',
            delivery: done(polish: PolishStatus.done, polished: 'Nicer'),
          ),
        ),
      );
      expect(find.text('Nicer'), findsOneWidget);
      await tester.tap(find.text(en.chat_view_original));
      await tester.pumpAndSettle();
      expect(find.text('konnichiwa'), findsOneWidget);
    });

    testWidgets('deliver does not replay on rebuild', (tester) async {
      await _pumpRaw(tester, msg(delivery: done()), deliver: true);
      await tester.pump(const Duration(milliseconds: 450));
      await _pumpRaw(tester, msg(delivery: done(base: 'hey')), deliver: true);
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('unknown or missing pet does not throw', (tester) async {
      await pumpLocalized(tester, card(msg(pet: 'dragon')));
      await pumpLocalized(tester, card(msg(pet: null)));
      expect(tester.takeException(), isNull);
    });

    testWidgets('500 chars and every locale do not overflow', (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final long = List.filled(500, 'あ').join();
      for (final locale in AppLocalizations.supportedLocales) {
        await pumpLocalized(
          tester,
          Scaffold(
            body: SingleChildScrollView(
              child: CourierCard(
                message: msg(
                  text: long,
                  delivery: done(
                    base: long.replaceAll('あ', 'a'),
                    polish: PolishStatus.done,
                    polished: 'p',
                  ),
                ),
                name: 'Yuki' * 10,
              ),
            ),
          ),
          locale: locale,
        );
        expect(tester.takeException(), isNull, reason: '$locale');
      }
    });

    testWidgets('semantics reads sender and text; time shown', (tester) async {
      final handle = tester.ensureSemantics();
      final m = msg(delivery: done());
      await pumpLocalized(tester, card(m));
      expect(find.bySemanticsLabel('Yuki: hello'), findsOneWidget);
      expect(
        find.text(DateFormat.Hm().format(m.createdAt.toLocal())),
        findsOneWidget,
      );
      handle.dispose();
    });
  });

  group('original label', () {
    testWidgets('names the original language when it is not mine', (
      tester,
    ) async {
      await pumpLocalized(
        tester,
        card(msg(srcLang: 'en', delivery: done()).withTarget('ja')),
      );
      expect(
        find.text(en.chat_view_original_lang(en.lang_name_en)),
        findsOneWidget,
      );
      expect(find.text(en.chat_view_original), findsNothing);
    });

    testWidgets('uses the UI language for the name', (tester) async {
      final zh = lookupAppLocalizations(const Locale('zh', 'Hans'));
      await pumpLocalized(
        tester,
        card(msg(srcLang: 'en', delivery: done()).withTarget('ja')),
        locale: const Locale.fromSubtags(
          languageCode: 'zh',
          scriptCode: 'Hans',
        ),
      );
      expect(
        find.text(zh.chat_view_original_lang(zh.lang_name_en)),
        findsOneWidget,
      );
      expect(zh.lang_name_en, '英语');
    });

    testWidgets('plain when the original is in my language', (tester) async {
      await pumpLocalized(
        tester,
        card(
          msg(
            srcLang: 'en',
            delivery: done(polish: PolishStatus.done, polished: 'Nicer'),
          ),
        ),
      );
      expect(find.text(en.chat_view_original), findsOneWidget);
    });

    testWidgets('no switch, no language name', (tester) async {
      await pumpLocalized(
        tester,
        card(msg(kind: MessageKind.phrase, delivery: done())),
      );
      expect(find.textContaining(en.lang_name_ja), findsNothing);
      await pumpLocalized(tester, card(msg(srcLang: 'en', delivery: done())));
      expect(find.textContaining(en.lang_name_en), findsNothing);
    });

    testWidgets('original label does not overflow in any locale', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      for (final locale in AppLocalizations.supportedLocales) {
        for (final src in ['zh-Hant', 'zh-Hans', 'en']) {
          await pumpLocalized(
            tester,
            Scaffold(
              body: CourierCard(
                message: msg(
                  srcLang: src,
                  delivery: done(polish: PolishStatus.done, polished: 'p'),
                ).withTarget('ko'),
                name: 'Yuki',
              ),
            ),
            locale: locale,
          );
          expect(tester.takeException(), isNull, reason: '$locale $src');
        }
      }
    });
  });

  testWidgets('long press calls onLongPress', (tester) async {
    var pressed = 0;
    await pumpLocalized(
      tester,
      Scaffold(
        body: CourierCard(
          message: msg(),
          name: 'Yuki',
          onLongPress: () => pressed++,
        ),
      ),
    );
    await tester.longPress(find.byType(CourierCard));
    expect(pressed, 1);
  });
}

Future<void> _pumpRaw(
  WidgetTester tester,
  ChatMessage m, {
  bool deliver = false,
  bool reduced = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
        child: child!,
      ),
      home: card(m, deliver: deliver),
    ),
  );
  await tester.pump();
}

extension on ChatMessage {
  /// This message as received by someone whose native language is [lang].
  ChatMessage withTarget(String lang) {
    final d = this.delivery!;
    return ChatMessage(
      id: id,
      conversation: conversation,
      senderId: senderId,
      senderNickname: senderNickname,
      senderPet: senderPet,
      mine: this.mine,
      kind: kind,
      srcLang: srcLang,
      text: text,
      polishRequested: polishRequested,
      createdAt: createdAt,
      delivery: ChatDelivery(
        id: d.id,
        targetLang: lang,
        translation: d.translation,
        polish: d.polish,
        baseText: d.baseText,
        polishedText: d.polishedText,
      ),
    );
  }
}
