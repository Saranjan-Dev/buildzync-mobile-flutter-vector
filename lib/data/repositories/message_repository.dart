import '../models/communication.dart';

/// Contract for confirmation-gated Owner–Contractor project chat (`OWN-SCR-030`).
abstract interface class MessageRepository {
  Future<List<ChatMessage>> getMessages(String projectId);

  Future<ChatMessage> sendMessage({
    required String projectId,
    required String text,
    String? attachmentName,
  });
}
