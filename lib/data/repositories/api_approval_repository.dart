import '../../core/money/money.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../models/decision.dart';
import 'approval_repository.dart';

/// `.NET` ASP.NET Core API v2.4 implementation of [ApprovalRepository].
final class ApiApprovalRepository implements ApprovalRepository {
  ApiApprovalRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<OwnerDecisionItem>> getDecisions(String projectId) async {
    try {
      return await _client.get<List<OwnerDecisionItem>>(
        '/projects/$projectId/decisions',
        parser: (data) {
          final rawList = data is List
              ? data
              : (data is Map<String, dynamic>
                    ? data['items'] as List<dynamic>? ?? const []
                    : const []);
          return rawList
              .whereType<Map<String, dynamic>>()
              .map(OwnerDecisionItem.fromJson)
              .toList(growable: false);
        },
      );
    } on NotFoundException {
      return const [];
    }
  }

  @override
  Future<OwnerDecisionItem?> getDecisionById(
    String projectId,
    String decisionId,
  ) async {
    try {
      return await _client.get<OwnerDecisionItem?>(
        '/owner/projects/$projectId/decisions/$decisionId',
        parser: (data) => data is Map<String, dynamic>
            ? OwnerDecisionItem.fromJson(data)
            : null,
      );
    } on NotFoundException {
      return null;
    }
  }

  @override
  Future<OwnerDecisionItem> selectFinishOption({
    required String projectId,
    required String decisionId,
    required String optionId,
    String? ownerNotes,
    required int expectedVersion,
  }) {
    return _client.post<OwnerDecisionItem>(
      '/owner/projects/$projectId/decisions/$decisionId/select-option',
      data: {
        'selectedOptionId': optionId,
        if (ownerNotes != null && ownerNotes.trim().isNotEmpty)
          'clientNotes': ownerNotes.trim(),
        'expectedVersion': expectedVersion,
      },
      parser: (data) =>
          OwnerDecisionItem.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<OwnerDecisionItem> rejectDecisionOptions({
    required String projectId,
    required String decisionId,
    required String reason,
    required int expectedVersion,
  }) {
    return _client.post<OwnerDecisionItem>(
      '/owner/projects/$projectId/decisions/$decisionId/reject',
      data: {
        'reason': reason.trim(),
        'expectedVersion': expectedVersion,
      },
      parser: (data) =>
          OwnerDecisionItem.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<OwnerDecisionItem> decideStandardMaterial({
    required String projectId,
    required String decisionId,
    required bool approve,
    String? notes,
    required int expectedVersion,
  }) {
    return _client.post<OwnerDecisionItem>(
      '/owner/projects/$projectId/decisions/$decisionId/standard-decision',
      data: {
        'approve': approve,
        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
        'expectedVersion': expectedVersion,
      },
      parser: (data) =>
          OwnerDecisionItem.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<OwnerDecisionItem> recordMaterialAdvancePayment({
    required String projectId,
    required String decisionId,
    required String bankName,
    required String referenceNumber,
    required Money amount,
    required DateTime sentDate,
  }) {
    return _client.post<OwnerDecisionItem>(
      '/owner/projects/$projectId/decisions/$decisionId/advance-remittance',
      data: {
        'bankName': bankName.trim(),
        'referenceNumber': referenceNumber.trim(),
        'amountMinorUnits': amount.toJson(),
        'sentDate': sentDate.toUtc().toIso8601String(),
      },
      parser: (data) =>
          OwnerDecisionItem.fromJson(data as Map<String, dynamic>),
    );
  }
}
