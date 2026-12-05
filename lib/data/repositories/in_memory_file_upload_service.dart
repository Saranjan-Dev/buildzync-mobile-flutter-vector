import 'file_upload_service.dart';
import 'in_memory_owner_store.dart';

/// Swappable in-memory [FileUploadService] for tests and offline verification.
final class InMemoryFileUploadService implements FileUploadService {
  InMemoryFileUploadService(this._store);

  final InMemoryOwnerStore _store;

  @override
  Future<FileUploadResult> uploadBytes({
    required List<int> bytes,
    required String fileName,
    String? category,
    String? projectId,
  }) async {
    await _store.delay();
    final id = _store.nextId('file');
    return FileUploadResult(
      fileId: id,
      fileUrl: '/uploads/$id/$fileName',
      fileName: fileName,
      contentType: 'application/octet-stream',
      sizeBytes: bytes.length,
      category: category ?? 'general',
      sha256Checksum: 'stub-sha256-$id',
      uploadedAt: DateTime.now().toUtc(),
    );
  }

  @override
  Future<FileUploadResult> uploadFilePath({
    required String filePath,
    String? fileName,
    String? category,
    String? projectId,
  }) async {
    final resolvedName = fileName ?? filePath.split(RegExp(r'[/\\]')).last;
    return uploadBytes(
      bytes: const [1, 2, 3],
      fileName: resolvedName,
      category: category,
      projectId: projectId,
    );
  }
}
