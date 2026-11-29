import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/message_merge.dart';

import 'chat_fixtures.dart';

void main() {
  ChatMessage received(ChatDelivery? d) => theirs(1, delivery: d);

  test('inserts when old is null', () {
    final next = received(delivery());
    expect(mergeMessage(null, next), same(next));
  });

  test('done is not overwritten by pending', () {
    final merged = mergeMessage(
      received(delivery(baseText: 'hello')),
      received(delivery(translation: TranslationStatus.pending)),
    ).delivery!;
    expect(merged.translation, TranslationStatus.done);
    expect(merged.baseText, 'hello');
  });

  test('failed is not overwritten by pending', () {
    final merged = mergeMessage(
      received(delivery(translation: TranslationStatus.failed)),
      received(delivery(translation: TranslationStatus.pending)),
    ).delivery!;
    expect(merged.translation, TranslationStatus.failed);
  });

  test('failed advances to done', () {
    final merged = mergeMessage(
      received(delivery(translation: TranslationStatus.failed)),
      received(delivery(baseText: 'hello')),
    ).delivery!;
    expect(merged.translation, TranslationStatus.done);
    expect(merged.baseText, 'hello');
  });

  test('done does not go back to failed', () {
    final merged = mergeMessage(
      received(delivery(baseText: 'hello')),
      received(delivery(translation: TranslationStatus.failed)),
    ).delivery!;
    expect(merged.translation, TranslationStatus.done);
    expect(merged.baseText, 'hello');
  });

  test('polish done survives a stale translation event', () {
    final merged = mergeMessage(
      received(
        delivery(
          baseText: 'hello',
          polish: PolishStatus.done,
          polishedText: 'Hello there!',
        ),
      ),
      received(delivery(baseText: 'hello')),
    ).delivery!;
    expect(merged.polish, PolishStatus.done);
    expect(merged.polishedText, 'Hello there!');
  });

  test('newer translation applies while older polish is kept', () {
    final merged = mergeMessage(
      received(
        delivery(
          translation: TranslationStatus.pending,
          polish: PolishStatus.pending,
        ),
      ),
      received(delivery(baseText: 'hello')),
    ).delivery!;
    expect(merged.translation, TranslationStatus.done);
    expect(merged.baseText, 'hello');
    expect(merged.polish, PolishStatus.pending);
  });

  test('newer polish applies while older translation is kept', () {
    final merged = mergeMessage(
      received(delivery(baseText: 'hello')),
      received(
        delivery(
          translation: TranslationStatus.pending,
          polish: PolishStatus.done,
          polishedText: 'Hello there!',
        ),
      ),
    ).delivery!;
    expect(merged.translation, TranslationStatus.done);
    expect(merged.baseText, 'hello');
    expect(merged.polish, PolishStatus.done);
    expect(merged.polishedText, 'Hello there!');
  });

  test('fallback is terminal', () {
    for (final stale in [
      PolishStatus.none,
      PolishStatus.pending,
      PolishStatus.done,
    ]) {
      final merged = mergeMessage(
        received(delivery(polish: PolishStatus.fallback)),
        received(delivery(polish: stale, polishedText: 'x')),
      ).delivery!;
      expect(merged.polish, PolishStatus.fallback);
      expect(merged.polishedText, isNull);
    }
  });

  test('done polish is terminal', () {
    final merged = mergeMessage(
      received(delivery(polish: PolishStatus.done, polishedText: 'x')),
      received(delivery(polish: PolishStatus.fallback)),
    ).delivery!;
    expect(merged.polish, PolishStatus.done);
    expect(merged.polishedText, 'x');
  });

  test('a delivery and a client id are never lost', () {
    expect(
      mergeMessage(received(delivery()), received(null)).delivery,
      isNotNull,
    );
    expect(
      mergeMessage(received(null), received(delivery())).delivery,
      isNotNull,
    );
    expect(mergeMessage(mine(1, clientMsgId: 'c1'), mine(1)).clientMsgId, 'c1');
  });

  test('unsettled covers unfinished translation and running polish', () {
    expect(received(null).unsettled, isFalse);
    expect(received(delivery()).unsettled, isFalse);
    for (final (d, unsettled) in [
      (delivery(polish: PolishStatus.fallback), false),
      (delivery(polish: PolishStatus.done), false),
      (delivery(polish: PolishStatus.pending), true),
      (delivery(translation: TranslationStatus.failed), true),
      (delivery(translation: TranslationStatus.pending), true),
    ]) {
      expect(
        received(d).unsettled,
        unsettled,
        reason: '${d.translation} ${d.polish}',
      );
    }
  });
}
