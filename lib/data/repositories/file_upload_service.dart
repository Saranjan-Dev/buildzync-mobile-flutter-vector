import 'package:flutter/foundation.dart';

import '../models/enums.dart';

/// Uploaded asset metadata returned by `POST /api/v1/files/upload`.
@immutable
final class FileUploadResult {
  const FileUploadResult({
    required this.fileId,
    required this.fileUrl,
    required this.fileName,
    required this.contentType,
    required this.sizeBytes,
    required this.category,
    required this.sha256Checksum,
    required this.uploadedAt,
  });

  final String fileId;
  final String fileUrl;
  final String fileName;
  final String contentType;
  final int sizeBytes;
  final String category;
  final String sha256Checksum;
  final DateTime uploadedAt;

  factory FileUploadResult.fromJson(Map<String, dynamic> json) {
    return FileUploadResult(
      fileId: json['fileId'] as String? ?? '',
      fileUrl: json['fileUrl'] as String? ?? '',
      fileName: json['fileName'] as String? ?? '',
      contentType:
          json['contentType'] as String? ?? 'application/octet-stream',
      sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
      category: json['category'] as String? ?? 'general',
      sha256Checksum: json['sha256Checksum'] as String? ?? '',
      uploadedAt: parseDateTimeOrEpoch(json['uploadedAt']),
    );
  }
}

/// Contract for multipart file uploads (`POST /api/v1/files/upload`).
abstract interface class FileUploadService {
  Future<FileUploadResult> uploadBytes({
    required List<int> bytes,
    required String fileName,
    String? category,
    String? projectId,
  });

  Future<FileUploadResult> uploadFilePath({
    required String filePath,
    String? fileName,
    String? category,
    String? projectId,
  });
}
