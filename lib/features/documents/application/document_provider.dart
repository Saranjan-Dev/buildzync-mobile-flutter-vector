import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/document.dart';
import '../../../data/models/enums.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../workspace/application/workspace_provider.dart';

typedef DocumentQuery = ({String projectId, String documentId});

final documentDetailProvider =
    FutureProvider.family<ProjectDocument?, DocumentQuery>((ref, query) {
      return ref
          .watch(documentRepositoryProvider)
          .getDocumentById(query.projectId, query.documentId);
    });

final class DocumentActionsNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<ProjectDocument> acknowledgeRevision({
    required String projectId,
    required String documentId,
    required String revisionId,
  }) async {
    final updated = await ref
        .read(documentRepositoryProvider)
        .acknowledgeDocumentRevision(
          projectId: projectId,
          documentId: documentId,
          revisionId: revisionId,
        );
    _invalidate(projectId, documentId, updated.category);
    return updated;
  }

  Future<ProjectDocument> addComment({
    required String projectId,
    required String documentId,
    required String revision,
    required String authorName,
    required String text,
  }) async {
    final updated = await ref
        .read(documentRepositoryProvider)
        .addDocumentComment(
          projectId: projectId,
          documentId: documentId,
          revision: revision,
          authorName: authorName,
          text: text,
        );
    _invalidate(projectId, documentId, updated.category);
    return updated;
  }

  void _invalidate(
    String projectId,
    String documentId,
    DocumentCategory category,
  ) {
    ref.invalidate(
      documentDetailProvider((projectId: projectId, documentId: documentId)),
    );
    ref.invalidate(
      projectDocumentsProvider((projectId: projectId, category: null)),
    );
    ref.invalidate(
      projectDocumentsProvider((projectId: projectId, category: category)),
    );
    ref.invalidate(workspaceSummaryProvider(projectId));
  }
}

final documentActionsProvider = NotifierProvider<DocumentActionsNotifier, void>(
  DocumentActionsNotifier.new,
);
