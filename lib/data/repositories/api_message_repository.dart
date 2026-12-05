import '../../core/network/api_client.dart';
import '../models/communication.dart';
import 'message_repository.dart';

/// `.NET` ASP.NET Core API v2.4 implementation of [MessageRepository].
final class ApiMessageRepository implements MessageRepository {
  ApiMessageRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<ChatMessage>> getMessages(String projectId) {
    return _client.get<List<ChatMessage>>(
      '/projects/$projectId/chat/messages',
      parser: (data) {
        final rawList = data is List
            ? data
            : (data as Map<String, dynamic>)['items'] as List<dynamic>? ??
                  const [];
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
    return _client.post<ChatMessage>(
      '/projects/$projectId/chat/messages',
      data: {
        'text': text.trim(),
        if (attachmentName != null && attachmentName.trim().isNotEmpty)
          'attachmentName': attachmentName.trim(),
      },
      parser: (data) => ChatMessage.fromJson(data as Map<String, dynamic>),
    );
  }
}
