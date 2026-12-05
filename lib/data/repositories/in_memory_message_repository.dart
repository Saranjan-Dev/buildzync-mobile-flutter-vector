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

  @override
  Future<List<ChatThread>> getThreads(String projectId) async {
    await _store.delay();
    final msgs = _store.messages.where((m) => m.projectId == projectId).toList();
    return [
      ChatThread(
        id: 'thread_${projectId}_owner_contractor',
        projectId: projectId,
        channelType: 'OwnerContractor',
        title: 'Owner - Contractor Chat',
        messageCount: msgs.length,
        updatedAt: msgs.isNotEmpty ? msgs.last.timestamp : DateTime.now().toUtc(),
      ),
    ];
  }

  @override
  Future<List<ChatMessage>> getThreadMessages(
    String projectId,
    String threadId,
  ) {
    return getMessages(projectId);
  }

  @override
  Future<ChatMessage> sendThreadMessage({
    required String projectId,
    required String threadId,
    required String text,
    String? attachmentFileAssetId,
    String? attachmentUrl,
  }) {
    return sendMessage(
      projectId: projectId,
      text: text,
      attachmentName: attachmentUrl ?? attachmentFileAssetId,
    );
  }
}
