import 'package:takwa/core/supabase/supabase_service.dart';

import '../data/circle_message.dart';

typedef CircleMessagesFetcher =
    Future<List<Map<String, dynamic>>> Function(String circleId);
typedef CircleMessageSender =
    Future<void> Function(String circleId, String body);

/// Circle chat over the `circle_messages` table (RLS: members only).
///
/// The fetch/send functions are injectable so the validation and
/// mapping logic is unit-testable without a backend; production wires
/// them to [SupabaseService] via [CircleChatService.fromSupabase].
class CircleChatService {
  CircleChatService({required this.fetcher, required this.sender});

  factory CircleChatService.fromSupabase(SupabaseService service) =>
      CircleChatService(
        fetcher: service.getCircleMessages,
        sender: (circleId, body) =>
            service.sendCircleMessage(circleId: circleId, body: body),
      );

  final CircleMessagesFetcher fetcher;
  final CircleMessageSender sender;

  static const maxBodyLength = 1000;

  /// Messages in [circleId], oldest first (the order the backend
  /// returns; re-sorted defensively by createdAt).
  Future<List<CircleMessage>> fetchMessages(String circleId) async {
    final rows = await fetcher(circleId);
    final messages = [for (final row in rows) CircleMessage.fromMap(row)];
    messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return messages;
  }

  /// Sends [body] after trimming; throws [ArgumentError] when the
  /// trimmed text is empty or longer than [maxBodyLength] (mirrors
  /// the CHECK constraint on circle_messages.body).
  Future<void> sendMessage(String circleId, String body) async {
    final trimmed = body.trim();
    if (trimmed.isEmpty || trimmed.length > maxBodyLength) {
      throw ArgumentError('Circle message must be 1–$maxBodyLength characters.');
    }
    await sender(circleId, trimmed);
  }
}
