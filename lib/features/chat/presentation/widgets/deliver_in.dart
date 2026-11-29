import 'package:material_ui/material_ui.dart';

/// Plays a ~400 ms slide-in of [child] once, when first built and [play] is
/// set, unless the system asks for reduced motion.
class DeliverIn extends StatefulWidget {
  const new({required this.child, required this.play, super.key});

  final Widget child;
  final bool play;

  @override
  State<DeliverIn> createState() => _DeliverInState();
}

class _DeliverInState extends State<DeliverIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );
  late final Animation<Offset> _slide = Tween(
    begin: const Offset(0, 0.4),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (widget.play && !MediaQuery.disableAnimationsOf(context)) {
      _controller.forward();
    } else {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _controller,
    child: SlideTransition(position: _slide, child: widget.child),
  );
}
