import '../../core/network/api_client.dart';
import '../models/document.dart';
import '../models/enums.dart';
import 'document_repository.dart';

/// `.NET` ASP.NET Core API v2.4 implementation of [DocumentRepository].
final class ApiDocumentRepository implements DocumentRepository {
  ApiDocumentRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<ProjectDocument>> getDocumentsForProject(
    String projectId, {
    DocumentCategory? category,
  }) {
    final query = category != null ? '?category=${category.name}' : '';
    return _client.get<List<ProjectDocument>>(
      '/projects/$projectId/documents$query',
      parser: (data) {
        final rawList = data is List
            ? data
            : (data as Map<String, dynamic>)['items'] as List<dynamic>? ??
                  const [];
        return rawList
            .whereType<Map<String, dynamic>>()
            .map(ProjectDocument.fromJson)
            .toList(growable: false);
      },
    );
  }

  @override
  Future<ProjectDocument?> getDocumentById(
    String projectId,
    String documentId,
  ) {
    return _client.get<ProjectDocument?>(
      '/projects/$projectId/documents/$documentId',
      parser: (data) =>
          data is Map<String, dynamic> ? ProjectDocument.fromJson(data) : null,
    );
  }

  @override
  Future<ProjectDocument> acknowledgeDocumentRevision({
    required String projectId,
    required String documentId,
    required String revisionId,
  }) async {
    await _client.post<void>(
      '/owner/projects/$projectId/documents/$documentId/acknowledge',
      data: {
        'revisionId': revisionId,
        'acknowledgedAt': DateTime.now().toUtc().toIso8601String(),
      },
      parser: (_) {},
    );
    final refreshed = await getDocumentById(projectId, documentId);
    if (refreshed == null) {
      throw StateError('Document $documentId not found after acknowledgement.');
    }
    return refreshed;
  }

  @override
  Future<ProjectDocument> addDocumentComment({
    required String projectId,
    required String documentId,
    required String revision,
    required String authorName,
    required String text,
  }) async {
    await _client.post<void>(
      '/projects/$projectId/documents/$documentId/comments',
      data: {
        'revision': revision,
        'text': text.trim(),
      },
      parser: (_) {},
    );
    final refreshed = await getDocumentById(projectId, documentId);
    if (refreshed == null) {
      throw StateError('Document $documentId not found after comment.');
    }
    return refreshed;
  }
}
