import 'package:material_ui/material_ui.dart';
import 'package:petbridge/features/chat/presentation/chat_route_guard.dart';

/// Direct messages with [peerId] in [roomId]. Placeholder until the page
/// itself is built.
class DmPage extends StatelessWidget {
  const new({required this.roomId, required this.peerId, super.key});

  final String roomId;
  final String peerId;

  @override
  Widget build(BuildContext context) => ChatRouteGuard(
    roomId: roomId,
    peerId: peerId,
    builder: (_, _, _) => const Scaffold(),
  );
}
