import 'package:material_ui/material_ui.dart';
import 'package:petbridge/features/chat/presentation/chat_route_guard.dart';

/// The room's notice board. Placeholder until the page itself is built.
class NoticePage extends StatelessWidget {
  const new({required this.roomId, super.key});

  final String roomId;

  @override
  Widget build(BuildContext context) =>
      ChatRouteGuard(roomId: roomId, builder: (_, _, _) => const Scaffold());
}
