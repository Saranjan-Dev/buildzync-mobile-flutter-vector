import '../models/document.dart';
import '../models/enums.dart';

/// Repository contract for Controlled Engineering Documents & Revisions
/// (`OWN-SCR-021`, `OWN-SCR-022`).
abstract interface class DocumentRepository {
  /// Returns Owner-visible published documents, optionally filtered by [category].
  Future<List<ProjectDocument>> getDocumentsForProject(
    String projectId, {
    DocumentCategory? category,
  });

  Future<ProjectDocument?> getDocumentById(String projectId, String documentId);

  /// Records Owner acknowledgement for an exact published [revisionId].
  Future<ProjectDocument> acknowledgeDocumentRevision({
    required String projectId,
    required String documentId,
    required String revisionId,
  });

  /// Adds a sheet-level clarification comment bound to a specific [revision].
  Future<ProjectDocument> addDocumentComment({
    required String projectId,
    required String documentId,
    required String revision,
    required String authorName,
    required String text,
  });
}
