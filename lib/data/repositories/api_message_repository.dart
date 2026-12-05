import '../../core/network/api_client.dart';
import '../models/communication.dart';
import 'message_repository.dart';

/// Live `.NET` ASP.NET Core Web API implementation of [MessageRepository].
final class ApiMessageRepository implements MessageRepository {
  ApiMessageRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<ChatMessage>> getMessages(String projectId) {
    return _client.get<List<ChatMessage>>(
      '/projects/$projectId/messages',
      parser: (data) {
        final rawList = data is List
            ? data
            : (data is Map<String, dynamic>
                  ? data['items'] as List<dynamic>? ?? const []
                  : const []);
        return rawList
            .whereType<Map<String, dynamic>>()
            .map(ChatMessage.fromJson)
            .toList(growable: false);
      },
    );
  }

  @override
  Future<ChatMessage> sendMessage({
    required String projectId,
    required String text,
    String? attachmentName,
  }) {
    final trimmed = text.trim();
    return _client.post<ChatMessage>(
      '/projects/$projectId/messages',
      data: {
        'text': trimmed.isNotEmpty ? trimmed : (attachmentName ?? 'Attachment'),
        if (attachmentName != null && attachmentName.trim().isNotEmpty)
          'attachmentUrl': attachmentName.trim(),
      },
      parser: (data) => ChatMessage.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<List<ChatThread>> getThreads(String projectId) {
    return _client.get<List<ChatThread>>(
      '/projects/$projectId/chat/threads',
      parser: (data) {
        final rawList = data is List
            ? data
            : (data is Map<String, dynamic>
                  ? data['items'] as List<dynamic>? ?? const []
                  : const []);
        return rawList
            .whereType<Map<String, dynamic>>()
            .map(ChatThread.fromJson)
            .toList(growable: false);
      },
    );
  }

  @override
  Future<List<ChatMessage>> getThreadMessages(
    String projectId,
    String threadId,
  ) {
    return _client.get<List<ChatMessage>>(
      '/projects/$projectId/chat/threads/$threadId/messages',
      parser: (data) {
        final rawList = data is List
            ? data
            : (data is Map<String, dynamic>
                  ? data['items'] as List<dynamic>? ?? const []
                  : const []);
        return rawList
            .whereType<Map<String, dynamic>>()
            .map(ChatMessage.fromJson)
            .toList(growable: false);
      },
    );
  }

  @override
  Future<ChatMessage> sendThreadMessage({
    required String projectId,
    required String threadId,
    required String text,
    String? attachmentFileAssetId,
    String? attachmentUrl,
  }) {
    return _client.post<ChatMessage>(
      '/projects/$projectId/chat/threads/$threadId/messages',
      data: {
        'text': text.trim(),
        if (attachmentFileAssetId != null &&
            attachmentFileAssetId.trim().isNotEmpty)
          'attachmentFileAssetId': attachmentFileAssetId.trim(),
        if (attachmentUrl != null && attachmentUrl.trim().isNotEmpty)
          'attachmentUrl': attachmentUrl.trim(),
      },
      parser: (data) => ChatMessage.fromJson(data as Map<String, dynamic>),
    );
  }
}
