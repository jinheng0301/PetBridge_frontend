import 'dart:async';
import 'dart:collection';

import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/room/application/celebration.dart';
import 'package:petbridge/features/room/presentation/decor/decor_art.dart';
import 'package:petbridge/features/room/presentation/decor/decor_layer.dart';
import 'package:petbridge/features/room/presentation/decor/decor_names.dart';
import 'package:petbridge/features/room/presentation/room_backdrop.dart';

/// What the scene under a [CelebrationHost] should play right now.
class CelebrationView {
  const new({
    this.selfHopTick = 0,
    this.confettiTick = 0,
    this.hiddenDecor = const {},
  });

  /// Grows by one each time the user's own pet should hop.
  final int selfHopTick;

  /// Grows by one each time confetti should burst around the user's pet.
  final int confettiTick;

  /// Unlocked decorations whose card has not landed yet: not drawn.
  final Set<String> hiddenDecor;
}

/// Plays a room's [celebrations] (spec 5.5): the own check-in (hop,
/// confetti, snackbars), other members' bonuses, and the unlock card (Y)
/// over the scene that [builder] draws. Cards only while [visible]; at most
/// three in a row; with reduced motion everything becomes snackbars.
class CelebrationHost extends StatefulWidget {
  const new({
    required this.celebrations,
    required this.visible,
    required this.builder,
    super.key,
  });

  final Stream<Celebration> celebrations;

  /// The room is on screen: room tab in front, this room selected, app
  /// resumed. Cards never wait for it and are never replayed.
  final bool visible;

  final Widget Function(BuildContext context, CelebrationView view) builder;

  @override
  State<CelebrationHost> createState() => _CelebrationHostState();
}

class _CelebrationHostState extends State<CelebrationHost>
    with TickerProviderStateMixin {
  static const _confetti = Duration(milliseconds: 1200);
  static const _maxCards = 3;
  static const _hold = Duration(seconds: 2);

  StreamSubscription<Celebration>? _sub;
  late final _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );
  late final _fly = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );

  var _hop = 0;
  var _confettiTick = 0;
  final _hidden = <String>{};
  final _queue = Queue<String>();

  /// Cards shown or queued since the queue was last empty.
  var _cardsInRun = 0;
  bool _running = false;

  /// Bumped to cancel the running queue.
  var _epoch = 0;
  String? _card;
  Completer<void>? _holding;
  Timer? _holdTimer;
  Future<void>? _selfDone;

  @override
  void initState() {
    super.initState();
    _sub = widget.celebrations.listen(_on);
  }

  @override
  void didUpdateWidget(CelebrationHost old) {
    super.didUpdateWidget(old);
    if (old.celebrations != widget.celebrations) {
      unawaited(_sub?.cancel());
      _sub = widget.celebrations.listen(_on);
    }
    if (old.visible && !widget.visible) _cancelCards();
  }

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    _holdTimer?.cancel();
    _pop.dispose();
    _fly.dispose();
    super.dispose();
  }

  bool get _calm => MediaQuery.disableAnimationsOf(context);

  void _on(Celebration c) {
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    switch (c) {
      case SelfCheckedIn(:final energyGained, :final bonusGained):
        if (!_calm) {
          setState(() {
            _hop++;
            _confettiTick++;
          });
          _selfDone = Future<void>.delayed(_confetti);
        }
        _toast(l.room_checkin_gained(energyGained));
        if (bonusGained > 0) _toast(l.room_checkin_bonus(bonusGained));
      case OtherCheckedIn(:final bonusGained):
        if (bonusGained > 0) _toast(l.room_checkin_bonus(bonusGained));
      case DecorUnlocked(:final itemId):
        if (_calm) {
          _toast(l.decor_unlocked_toast(decorName(l, itemId)));
          return;
        }
        if (!widget.visible || _cardsInRun >= _maxCards) return;
        if (!decorBounds.containsKey(itemId) || _hidden.contains(itemId)) {
          return;
        }
        _cardsInRun++;
        setState(() => _hidden.add(itemId));
        _queue.add(itemId);
        unawaited(_runQueue());
    }
  }

  void _toast(String text) =>
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(text)));

  Future<void> _runQueue() async {
    if (_running) return;
    _running = true;
    final epoch = _epoch;
    try {
      while (_queue.isNotEmpty) {
        final self = _selfDone;
        if (self != null) await self;
        if (!mounted || epoch != _epoch) return;
        await _showCard(_queue.removeFirst());
        if (!mounted || epoch != _epoch) return;
      }
      _cardsInRun = 0;
    } on TickerCanceled {
      // Cancelled by _cancelCards.
    } finally {
      if (epoch == _epoch) _running = false;
    }
  }

  Future<void> _showCard(String id) async {
    setState(() => _card = id);
    _fly.value = 0;
    await _pop.forward(from: 0).orCancel;
    final holding = _holding = Completer<void>();
    _holdTimer = Timer(_hold, _skip);
    await holding.future;
    _holdTimer?.cancel();
    if (!mounted || _card != id) return;
    await _fly.forward(from: 0).orCancel;
    if (!mounted) return;
    setState(() {
      _card = null;
      _hidden.remove(id);
    });
  }

  /// Ends the hold early (a tap on the dim or the card).
  void _skip() {
    final h = _holding;
    if (h != null && !h.isCompleted) h.complete();
  }

  void _cancelCards() {
    _epoch++;
    _running = false;
    _queue.clear();
    _cardsInRun = 0;
    _skip();
    _holdTimer?.cancel();
    // Stopping cancels the running card's await (TickerCanceled).
    _pop.stop();
    _fly.stop();
    setState(() {
      _card = null;
      _hidden.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final view = CelebrationView(
      selfHopTick: _hop,
      confettiTick: _confettiTick,
      hiddenDecor: {..._hidden},
    );
    final card = _card;
    return LayoutBuilder(
      builder: (context, box) => Stack(
        fit: StackFit.expand,
        children: [
          widget.builder(context, view),
          if (card != null) ..._cardLayer(context, card, box.biggest),
        ],
      ),
    );
  }

  List<Widget> _cardLayer(BuildContext context, String id, Size size) {
    final l = AppLocalizations.of(context);
    final bounds = decorBounds[id]!;
    final target = Offset(
      bounds.center.dx * size.width / RoomBackdropPainter.designWidth,
      bounds.center.dy * size.height / RoomBackdropPainter.designHeight,
    );
    final centre = size.center(Offset.zero);
    return [
      AnimatedBuilder(
        animation: Listenable.merge([_pop, _fly]),
        builder: (_, _) => GestureDetector(
          key: const Key('unlock-dim'),
          behavior: HitTestBehavior.opaque,
          onTap: _skip,
          child: ColoredBox(
            color: Color.fromRGBO(0, 0, 0, 0.3 * _pop.value * (1 - _fly.value)),
          ),
        ),
      ),
      AnimatedBuilder(
        animation: Listenable.merge([_pop, _fly]),
        builder: (_, child) {
          final pop = Curves.easeOutBack.transform(_pop.value);
          final fly = Curves.easeInCubic.transform(_fly.value);
          final at = Offset.lerp(centre, target, fly)!;
          return Positioned(
            left: at.dx - 80,
            top: at.dy - 70,
            width: 160,
            height: 140,
            child: Opacity(
              opacity: (_pop.value * (1 - fly)).clamp(0, 1),
              child: Transform.scale(
                scale: (0.7 + 0.3 * pop) * (1 - 0.7 * fly),
                child: child,
              ),
            ),
          );
        },
        child: GestureDetector(
          key: const Key('unlock-card'),
          onTap: _skip,
          child: DecoratedBox(
            key: Key('unlock-card-$id'),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 24,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
              child: Column(
                children: [
                  Text(
                    l.decor_unlocked_card,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFFA89584),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Expanded(child: DecorThumb(itemId: id)),
                  const SizedBox(height: 6),
                  Text(
                    decorName(l, id),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF5A4636),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ];
  }
}
