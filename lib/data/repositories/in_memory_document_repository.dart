import '../models/document.dart';
import '../models/enums.dart';
import 'document_repository.dart';
import 'in_memory_owner_store.dart';

/// Swappable in-memory [DocumentRepository] backed by [InMemoryOwnerStore].
final class InMemoryDocumentRepository implements DocumentRepository {
  InMemoryDocumentRepository(this._store);

  final InMemoryOwnerStore _store;

  @override
  Future<List<ProjectDocument>> getDocumentsForProject(
    String projectId, {
    DocumentCategory? category,
  }) async {
    await _store.delay();
    final filtered = <ProjectDocument>[];
    for (final doc in _store.documents) {
      if (doc.projectId != projectId) continue;
      if (category != null && doc.category != category) continue;
      final publishedRevisions = doc.revisions
          .where((r) => r.isPublishedToOwner && !r.isWithdrawn)
          .toList(growable: false);
      if (publishedRevisions.isEmpty) continue;
      filtered.add(doc.copyWith(revisions: publishedRevisions));
    }
    return List<ProjectDocument>.unmodifiable(filtered);
  }

  @override
  Future<ProjectDocument?> getDocumentById(
    String projectId,
    String documentId,
  ) async {
    await _store.delay();
    final doc = _store.documents
        .where((d) => d.projectId == projectId && d.id == documentId)
        .firstOrNull;
    if (doc == null) return null;
    final publishedRevisions = doc.revisions
        .where((r) => r.isPublishedToOwner && !r.isWithdrawn)
        .toList(growable: false);
    return doc.copyWith(revisions: publishedRevisions);
  }

  @override
  Future<ProjectDocument> acknowledgeDocumentRevision({
    required String projectId,
    required String documentId,
    required String revisionId,
  }) async {
    await _store.delay();
    final idx = _store.documents.indexWhere(
      (d) => d.id == documentId && d.projectId == projectId,
    );
    if (idx < 0) {
      throw StateError('Document $documentId not found.');
    }
    final current = _store.documents[idx];
    final now = DateTime.now().toUtc();
    var matched = false;
    final updatedRevisions = current.revisions.map((rev) {
      if (rev.id == revisionId) {
        matched = true;
        return rev.copyWith(
          isAcknowledgedByOwner: true,
          acknowledgedAt: now,
        );
      }
      return rev;
    }).toList(growable: false);

    if (!matched) {
      throw StateError('Revision $revisionId not found on document $documentId.');
    }

    final updated = current.copyWith(revisions: updatedRevisions);
    _store.documents[idx] = updated;
    return updated;
  }

  @override
  Future<ProjectDocument> addDocumentComment({
    required String projectId,
    required String documentId,
    required String revision,
    required String authorName,
    required String text,
  }) async {
    await _store.delay();
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Comment text cannot be empty.');
    }
    final idx = _store.documents.indexWhere(
      (d) => d.id == documentId && d.projectId == projectId,
    );
    if (idx < 0) {
      throw StateError('Document $documentId not found.');
    }
    final current = _store.documents[idx];
    final comment = DocumentComment(
      id: _store.nextId('dcom'),
      authorRole: 'ProjectOwner',
      authorName: authorName,
      text: trimmed,
      revision: revision,
      timestamp: DateTime.now().toUtc(),
    );
    final updated = current.copyWith(
      comments: [...current.comments, comment],
    );
    _store.documents[idx] = updated;
    return updated;
  }
}
