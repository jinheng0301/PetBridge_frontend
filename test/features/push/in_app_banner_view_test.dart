import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/app.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/push/application/in_app_banner.dart';
import 'package:petbridge/features/push/application/push_taps.dart';
import 'package:petbridge/features/push/presentation/in_app_banner_view.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';

import '../../helpers/pump_app.dart';

/// Holds whatever banner the test sets; nothing arrives by itself.
class _Banner extends InAppBanner {
  @override
  ShownBanner? build() => null;

  ShownBanner? get shown => state;
  set shown(ShownBanner? b) => state = b;
}

const _kai = ShownBanner(
  kind: BannerKind.joined,
  roomId: 'r1',
  route: Routes.home,
  nickname: 'Kai',
  petType: 'clever_fox',
);

void main() {
  late List<String> went;

  setUp(() => went = []);

  Future<ProviderContainer> pump(
    WidgetTester tester, {
    bool disableAnimations = false,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          inAppBannerProvider.overrideWith(_Banner.new),
          pushNavigateProvider.overrideWithValue(went.add),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(disableAnimations: disableAnimations),
            child: InAppBannerHost(child: child!),
          ),
          home: const Scaffold(body: Text('PAGE')),
        ),
      ),
    );
    return ProviderScope.containerOf(tester.element(find.text('PAGE')));
  }

  void show(ProviderContainer c, ShownBanner b) =>
      (c.read(inAppBannerProvider.notifier) as _Banner).shown = b;

  testWidgets('shows nickname and text over the page', (tester) async {
    final c = await pump(tester);
    show(c, _kai);
    await tester.pumpAndSettle();
    expect(find.text('Kai'), findsOneWidget);
    expect(find.text(en.banner_member_joined('Kai')), findsOneWidget);
    expect(find.text('PAGE'), findsOneWidget);
  });

  testWidgets('every kind has its text', (tester) async {
    final c = await pump(tester);
    final texts = {
      BannerKind.message: en.banner_message('Kai'),
      BannerKind.checkin: en.banner_checkin('Kai'),
      BannerKind.leaving: en.banner_member_leaving('Kai'),
      BannerKind.returned: en.banner_member_returned('Kai'),
    };
    for (final MapEntry(:key, :value) in texts.entries) {
      show(
        c,
        ShownBanner(kind: key, roomId: 'r1', route: '/x', nickname: 'Kai'),
      );
      await tester.pumpAndSettle();
      expect(find.text(value), findsOneWidget, reason: '$key');
    }
  });

  testWidgets('missing nickname uses someone', (tester) async {
    final c = await pump(tester);
    show(
      c,
      const ShownBanner(kind: BannerKind.joined, roomId: 'r1', route: '/x'),
    );
    await tester.pumpAndSettle();
    expect(find.text(en.banner_someone), findsOneWidget);
    expect(
      find.text(en.banner_member_joined(en.banner_someone)),
      findsOneWidget,
    );
  });

  testWidgets('swipe up dismisses', (tester) async {
    final c = await pump(tester);
    show(c, _kai);
    await tester.pumpAndSettle();
    await tester.fling(find.text('Kai'), const Offset(0, -200), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Kai'), findsNothing);
    expect(c.read(inAppBannerProvider), isNull);
  });

  testWidgets('tap opens the room and page', (tester) async {
    final c = await pump(tester);
    show(c, _kai);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kai'));
    await tester.pumpAndSettle();
    expect(went, [Routes.home]);
    expect(c.read(selectedRoomIdProvider), 'r1');
    expect(find.text('Kai'), findsNothing);
  });

  testWidgets('with animations off it appears at once', (tester) async {
    final c = await pump(tester, disableAnimations: true);
    show(c, _kai);
    await tester.pump();
    expect(find.text('Kai'), findsOneWidget);
  });
}
