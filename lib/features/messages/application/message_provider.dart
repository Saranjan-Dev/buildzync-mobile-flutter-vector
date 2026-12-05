import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/communication.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../workspace/application/workspace_provider.dart';

final projectMessagesProvider =
    FutureProvider.family<List<ChatMessage>, String>((ref, projectId) {
      return ref.watch(messageRepositoryProvider).getMessages(projectId);
    });

final class MessageActionsNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<ChatMessage> sendMessage({
    required String projectId,
    required String text,
    String? attachmentName,
  }) async {
    state = const AsyncLoading();
    try {
      final created = await ref
          .read(messageRepositoryProvider)
          .sendMessage(
            projectId: projectId,
            text: text,
            attachmentName: attachmentName,
          );
      ref.invalidate(projectMessagesProvider(projectId));
      ref.invalidate(workspaceSummaryProvider(projectId));
      state = const AsyncData(null);
      return created;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
}

final messageActionsProvider =
    NotifierProvider<MessageActionsNotifier, AsyncValue<void>>(
      MessageActionsNotifier.new,
    );
