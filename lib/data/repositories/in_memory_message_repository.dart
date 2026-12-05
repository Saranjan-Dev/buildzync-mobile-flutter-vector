import '../models/communication.dart';
import 'in_memory_owner_store.dart';
import 'message_repository.dart';

/// Swappable in-memory [MessageRepository] backed by [InMemoryOwnerStore].
final class InMemoryMessageRepository implements MessageRepository {
  InMemoryMessageRepository(this._store);

  final InMemoryOwnerStore _store;

  @override
  Future<List<ChatMessage>> getMessages(String projectId) async {
    await _store.delay();
    return _store.messages
        .where((m) => m.projectId == projectId)
        .toList(growable: false);
  }

  @override
  Future<ChatMessage> sendMessage({
    required String projectId,
    required String text,
    String? attachmentName,
  }) async {
    await _store.delay();
    if (text.trim().isEmpty && (attachmentName == null || attachmentName.isEmpty)) {
      throw ArgumentError('Message text or attachment is required.');
    }
    final msg = ChatMessage(
      id: _store.nextId('msg'),
      projectId: projectId,
      senderName: _store.ownerProfile.name,
      senderRole: 'Owner',
      text: text.trim(),
      attachmentName: attachmentName,
      timestamp: DateTime.now().toUtc(),
    );
    _store.messages.add(msg);
    return msg;
  }
}
