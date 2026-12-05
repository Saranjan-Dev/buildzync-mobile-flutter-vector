import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import 'file_upload_service.dart';

/// Live `.NET` multipart upload adapter for `POST /api/v1/files/upload`.
final class ApiFileUploadService implements FileUploadService {
  ApiFileUploadService(this._client);

  final ApiClient _client;

  @override
  Future<FileUploadResult> uploadBytes({
    required List<int> bytes,
    required String fileName,
    String? category,
    String? projectId,
  }) async {
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: fileName),
      if (category != null && category.trim().isNotEmpty)
        'category': category.trim(),
      if (projectId != null && projectId.trim().isNotEmpty)
        'projectId': projectId.trim(),
    });
    return _client.postMultipart<FileUploadResult>(
      '/files/upload',
      formData: formData,
      parser: (data) => FileUploadResult.fromJson(
        data is Map<String, dynamic> ? data : const <String, dynamic>{},
      ),
    );
  }

  @override
  Future<FileUploadResult> uploadFilePath({
    required String filePath,
    String? fileName,
    String? category,
    String? projectId,
  }) async {
    final multipartFile = await MultipartFile.fromFile(
      filePath,
      filename: fileName,
    );
    final formData = FormData.fromMap({
      'file': multipartFile,
      if (category != null && category.trim().isNotEmpty)
        'category': category.trim(),
      if (projectId != null && projectId.trim().isNotEmpty)
        'projectId': projectId.trim(),
    });
    return _client.postMultipart<FileUploadResult>(
      '/files/upload',
      formData: formData,
      parser: (data) => FileUploadResult.fromJson(
        data is Map<String, dynamic> ? data : const <String, dynamic>{},
      ),
    );
  }
}
