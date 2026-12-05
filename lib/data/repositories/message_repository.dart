import '../models/communication.dart';

/// Contract for confirmation-gated Owner–Contractor project chat (`OWN-SCR-030`).
abstract interface class MessageRepository {
  Future<List<ChatMessage>> getMessages(String projectId);

  Future<ChatMessage> sendMessage({
    required String projectId,
    required String text,
    String? attachmentName,
  });

  Future<List<ChatThread>> getThreads(String projectId);

  Future<List<ChatMessage>> getThreadMessages(
    String projectId,
    String threadId,
  );

  Future<ChatMessage> sendThreadMessage({
    required String projectId,
    required String threadId,
    required String text,
    String? attachmentFileAssetId,
    String? attachmentUrl,
  });
}
