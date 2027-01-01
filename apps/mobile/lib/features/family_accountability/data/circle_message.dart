/// One message in a circle chat, mapped from a `circle_messages` row
/// (see supabase/migrations/20260930120000_add_circle_messages.sql).
class CircleMessage {
  const CircleMessage({
    required this.id,
    required this.circleId,
    required this.senderId,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String circleId;
  final String senderId;
  final String body;
  final DateTime createdAt;

  factory CircleMessage.fromMap(Map<String, dynamic> map) => CircleMessage(
    id: map['id'] as String? ?? '',
    circleId: map['circle_id'] as String? ?? '',
    senderId: map['sender_id'] as String? ?? '',
    body: map['body'] as String? ?? '',
    createdAt:
        DateTime.tryParse(map['created_at'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0),
  );

  bool isFrom(String userId) => senderId == userId;
}
