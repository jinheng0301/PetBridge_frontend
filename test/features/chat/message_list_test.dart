import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:petbridge/core/clock.dart';
import 'package:petbridge/core/db/uuid_v7.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/chat_sync.dart';
import 'package:petbridge/features/chat/application/conversation_entries.dart';
import 'package:petbridge/features/chat/data/chat_store.dart';
import 'package:petbridge/features/chat/presentation/widgets/message_list.dart';

import '../../helpers/pump_app.dart';
import 'chat_fixtures.dart';
import 'chat_page_harness.dart';

/// Message number [n] from the peer, [n] minutes after [kT0] unless [at].
SentEntry m(int n, {DateTime? at}) {
  final t = at ?? kT0.add(Duration(minutes: n));
  return SentEntry(
    ChatMessage(
      id:
          '${uuidV7Floor(t).substring(0, 14)}7abc-8abc-'
          '${n.toRadixString(16).padLeft(12, '0')}',
      conversation: kDm,
      senderId: kPeer,
      mine: false,
      kind: MessageKind.text,
      srcLang: 'en',
      text: 'm$n',
      polishRequested: false,
      createdAt: t,
    ),
  );
}

List<SentEntry> range(int from, int to) => [
  for (var n = from; n < to; n++) m(n),
];

const _second = Duration(seconds: 1);

DateTime _created(ChatEntry e) => switch (e) {
  SentEntry(:final message) => message.createdAt,
  UnsentEntry(:final item) => item.createdAt,
};

class MockChatStore extends Mock implements ChatStore;

void main() {
  late MockChatSync sync;
  late FakeEntries entries;
  late MockChatStore store;

  /// The lines built with the delivery animation.
  late Set<String> animated;

  /// The time, unless null: a second after the newest entry.
  DateTime? clockNow;

  setUp(() {
    sync = MockChatSync();
    entries = FakeEntries();
    registerFallbackValue(kDm);
    store = MockChatStore();
    when(() => store.markRead(any(), any())).thenAnswer((_) async {});
    animated = {};
    clockNow = null;
    when(() => sync.openConversation(kDm)).thenAnswer((_) async {});
    when(() => sync.loadOlder(kDm)).thenAnswer((_) async => false);
  });
  tearDown(() => entries.close());

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    List<Override>? syncOverrides,
  }) => pumpLocalized(
    tester,
    locale: locale,
    Scaffold(
      body: MessageList(
        conversation: kDm,
        itemBuilder: (context, entry, {required deliver}) {
          final text = switch (entry) {
            SentEntry(:final message) => message.text,
            UnsentEntry(:final item) => item.text ?? '',
          };
          if (deliver) animated.add(text);
          return SizedBox(height: 80, child: Text(text));
        },
      ),
    ),
    overrides: [
      conversationEntriesProvider.overrideWith((ref, c) => entries.stream()),
      chatStoreProvider.overrideWithValue(store),
      clockProvider.overrideWithValue(
        () => clockNow ?? _created(entries.current.last).add(_second),
      ),
      ...syncOverrides ?? [chatSyncProvider.overrideWithValue(sync)],
    ],
  );

  Finder visible(String text) => find.text(text).hitTestable();

  Future<void> scrollUp(WidgetTester tester, double by) async {
    await tester.drag(find.byType(CustomScrollView), Offset(0, by));
    // Not settle: a loading spinner may be turning.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('opening loads the newest page', (tester) async {
    entries.current = range(100, 103);
    await pump(tester);

    entries.set(range(100, 104));
    await tester.pumpAndSettle();

    verify(() => sync.openConversation(kDm)).called(1);
    // It opens at the newest.
    expect(visible('m103'), findsOneWidget);
  });

  testWidgets('shows cached entries when that fails', (tester) async {
    when(() => sync.openConversation(kDm))
        .thenThrow(const AppFailure(AppFailure.network));
    entries.current = range(100, 102);
    await pump(tester);

    expect(visible('m100'), findsOneWidget);
    expect(visible('m101'), findsOneWidget);
    expect(find.text(en.err_NETWORK), findsNothing);
    expect(find.text(en.common_retry), findsNothing);
  });

  testWidgets('nothing cached and the opening failed: a retry', (tester) async {
    when(() => sync.openConversation(kDm))
        .thenThrow(const AppFailure(AppFailure.network));
    await pump(tester);

    expect(find.text(en.err_NETWORK), findsOneWidget);
    await tester.tap(find.text(en.common_retry));
    await tester.pumpAndSettle();
    verify(() => sync.openConversation(kDm)).called(2);
  });

  testWidgets('an empty conversation says so', (tester) async {
    await pump(tester);
    expect(find.text(en.chat_no_messages), findsOneWidget);
  });

  testWidgets('scrolling to the top loads older once and stops at the start', (
    tester,
  ) async {
    entries.current = range(100, 130);
    var calls = 0;
    final first = Completer<bool>();
    when(() => sync.loadOlder(kDm)).thenAnswer((_) {
      calls++;
      return calls == 1 ? first.future : Future.value(false);
    });
    await pump(tester);
    expect(calls, 0);

    await scrollUp(tester, 4000);
    await scrollUp(tester, 4000);
    expect(calls, 1, reason: 'one request at a time');

    entries.set([...range(90, 100), ...entries.current]);
    first.complete(true);
    await tester.pump();
    await tester.pumpAndSettle();
    // The older page came in above: what was on screen stays put.
    expect(visible('m100'), findsOneWidget);
    expect(calls, 1);

    await scrollUp(tester, 4000);
    expect(visible('m90'), findsOneWidget);
    expect(calls, 2);

    await scrollUp(tester, 4000);
    await scrollUp(tester, 4000);
    expect(calls, 2, reason: 'the start was reached');
  });

  testWidgets('day separators by local day', (tester) async {
    final late = DateTime(2026, 11, 24, 23, 30);
    final early = DateTime(2026, 11, 25, 0, 30);
    entries.current = [
      m(1, at: late),
      m(2, at: late.add(const Duration(minutes: 10))),
      m(3, at: early),
    ];
    await pump(tester);

    expect(find.text(DateFormat.yMMMd('en').format(late)), findsOneWidget);
    expect(find.text(DateFormat.yMMMd('en').format(early)), findsOneWidget);
    final first = tester.getTopLeft(find.text('m1')).dy;
    final separator = tester
        .getTopLeft(find.text(DateFormat.yMMMd('en').format(early)))
        .dy;
    expect(separator, greaterThan(first));
    expect(separator, lessThan(tester.getTopLeft(find.text('m3')).dy));
  });

  testWidgets('at the bottom new messages scroll in', (tester) async {
    entries.current = range(100, 130);
    await pump(tester);
    expect(visible('m129'), findsOneWidget);

    entries.set(range(100, 131));
    await tester.pumpAndSettle();

    expect(visible('m130'), findsOneWidget);
    expect(animated, {'m130'});
    expect(find.text(en.chat_new_messages), findsNothing);
  });

  testWidgets('scrolled up shows the new-messages button', (tester) async {
    entries.current = range(100, 130);
    await pump(tester);
    await scrollUp(tester, 1500);
    final before = tester.getTopLeft(find.text('m110')).dy;

    entries.set(range(100, 131));
    await tester.pumpAndSettle();

    expect(find.text(en.chat_new_messages), findsOneWidget);
    expect(visible('m130'), findsNothing);
    expect(tester.getTopLeft(find.text('m110')).dy, before);

    await tester.tap(find.text(en.chat_new_messages));
    await tester.pumpAndSettle();
    expect(visible('m130'), findsOneWidget);
    expect(find.text(en.chat_new_messages), findsNothing);
  });

  testWidgets('read marks: opening, held while scrolled up, then the pill', (
    tester,
  ) async {
    entries.current = range(100, 130);
    await pump(tester);
    // Opening marks the newest.
    verify(() => store.markRead(kDm, m(129).message.id)).called(1);
    await scrollUp(tester, 1500);

    entries.set(range(100, 131));
    await tester.pumpAndSettle();
    expect(find.text(en.chat_new_messages), findsOneWidget);
    verifyNever(() => store.markRead(kDm, m(130).message.id));

    await tester.tap(find.text(en.chat_new_messages));
    await tester.pumpAndSettle();
    verify(() => store.markRead(kDm, m(130).message.id)).called(1);
  });

  testWidgets('read marks: scrolling back to the bottom marks', (tester) async {
    entries.current = range(100, 130);
    await pump(tester);
    await scrollUp(tester, 1500);
    entries.set(range(100, 132));
    await tester.pumpAndSettle();
    verifyNever(() => store.markRead(kDm, m(131).message.id));

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -5000));
    await tester.pumpAndSettle();
    verify(() => store.markRead(kDm, m(131).message.id)).called(1);
  });

  testWidgets('only live arrivals animate', (tester) async {
    final opening = Completer<void>();
    when(() => sync.openConversation(kDm)).thenAnswer((_) => opening.future);
    entries.current = range(100, 102);
    await pump(tester);

    // Brought by the opening: history.
    entries.set(range(100, 103));
    await tester.pump();
    opening.complete();
    await tester.pumpAndSettle();

    entries.set(range(100, 104));
    await tester.pumpAndSettle();

    expect(animated, {'m103'});
  });

  testWidgets('what arrives late is not delivered with the animation', (
    tester,
  ) async {
    entries.current = range(100, 102);
    await pump(tester);
    clockNow = kT0.add(const Duration(minutes: 200));

    // Created long ago: caught up, not live.
    entries.set([...range(100, 103)]);
    await tester.pumpAndSettle();
    // Created a moment ago.
    entries.set([
      ...range(100, 103),
      m(300, at: clockNow!.subtract(const Duration(seconds: 5))),
    ]);
    await tester.pumpAndSettle();

    expect(animated, {'m300'});
  });

  testWidgets('half a screen up: the button, and nothing moves', (
    tester,
  ) async {
    entries.current = range(100, 130);
    await pump(tester);
    await scrollUp(tester, 300);
    final before = tester.getTopLeft(find.text('m125')).dy;

    entries.set(range(100, 131));
    await tester.pumpAndSettle();

    expect(find.text(en.chat_new_messages), findsOneWidget);
    expect(tester.getTopLeft(find.text('m125')).dy, before);
    expect(visible('m130'), findsNothing);
  });

  testWidgets('a new message while older ones load goes below', (tester) async {
    entries.current = range(100, 130);
    final older = Completer<bool>();
    when(() => sync.loadOlder(kDm)).thenAnswer((_) => older.future);
    await pump(tester);
    await scrollUp(tester, 4000);
    verify(() => sync.loadOlder(kDm)).called(1);
    final before = tester.getTopLeft(find.text('m100')).dy;

    entries.set(range(100, 131));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text(en.chat_new_messages), findsOneWidget);
    expect(tester.getTopLeft(find.text('m100')).dy, before);

    older.complete(false);
    await tester.pumpAndSettle();
    await tester.tap(find.text(en.chat_new_messages));
    await tester.pumpAndSettle();
    expect(visible('m130'), findsOneWidget);
    expect(animated, {'m130'});
  });

  testWidgets('asks for the next older page only once the last one is in', (
    tester,
  ) async {
    entries.current = range(100, 130);
    var calls = 0;
    when(() => sync.loadOlder(kDm)).thenAnswer((_) async {
      calls++;
      return true;
    });
    await pump(tester);
    await scrollUp(tester, 4000);
    // Answered, but the store has not emitted the page yet.
    await tester.pumpAndSettle();
    expect(calls, 1);

    // It comes in later, above: the user is no longer at the top.
    entries.set([...range(90, 100), ...entries.current]);
    await tester.pumpAndSettle();
    expect(calls, 1);

    await scrollUp(tester, 4000);
    expect(calls, 2);
  });

  testWidgets('opens once the sync is there', (tester) async {
    entries.current = range(100, 102);
    final slot = NotifierProvider<SyncSlot, ChatSync?>(SyncSlot.new);
    await pump(
      tester,
      syncOverrides: [chatSyncProvider.overrideWith((ref) => ref.watch(slot))],
    );
    verifyNever(() => sync.openConversation(kDm));

    ProviderScope.containerOf(tester.element(find.byType(MessageList)))
        .read(slot.notifier)
        .set(sync);
    await tester.pumpAndSettle();
    verify(() => sync.openConversation(kDm)).called(1);
  });

  for (final locale in kLocales) {
    testWidgets('360 wide in $locale: separator and button fit', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(360, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      entries.current = range(100, 130);
      await pump(tester, locale: locale);
      await scrollUp(tester, 1500);
      entries.set(range(100, 131));
      await tester.pumpAndSettle();

      final l = lookupAppLocalizations(locale);
      expect(find.text(l.chat_new_messages), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('360 wide in $locale: a day separator fits', (tester) async {
      tester.view
        ..physicalSize = const Size(360, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final day = DateTime(2026, 11, 24, 23);
      entries.current = [m(1, at: day)];
      await pump(tester, locale: locale);

      final tag = locale.toString();
      final format = DateFormat.yMMMd(
        DateFormat.localeExists(tag) ? tag : locale.languageCode,
      );
      expect(find.text(format.format(day)), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

/// Where the test puts the sync once it exists.
class SyncSlot extends Notifier<ChatSync?> {
  @override
  ChatSync? build() => null;

  // A notifier's API is methods.
  // ignore: use_setters_to_change_properties
  void set(ChatSync sync) => state = sync;
}
