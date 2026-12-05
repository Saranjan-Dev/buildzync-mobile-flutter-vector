/// Shared enum definitions and JSON serialization helpers for Owner entities.
library;

T enumFromJson<T extends Enum>(
  List<T> values,
  Object? raw, {
  required T fallback,
}) {
  if (raw == null) return fallback;
  final normalized = _normalizeToken(raw.toString());
  for (final value in values) {
    if (_normalizeToken(value.name) == normalized) {
      return value;
    }
  }
  return fallback;
}

String _normalizeToken(String input) =>
    input.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toLowerCase();

DateTime? tryParseDateTime(Object? raw) {
  if (raw is DateTime) return raw;
  if (raw is String && raw.isNotEmpty) return DateTime.tryParse(raw);
  return null;
}

DateTime parseDateTimeOrEpoch(Object? raw) =>
    tryParseDateTime(raw) ??
    DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

List<String> parseStringList(Object? raw) {
  if (raw is List) {
    return raw.map((e) => e.toString()).toList(growable: false);
  }
  return const [];
}

enum ProjectStatus {
  draft,
  tenderReady,
  directRequest,
  tendering,
  awarded,
  active,
  onHold,
  completed,
  handedOver;

  static ProjectStatus fromJson(Object? raw) =>
      enumFromJson(values, raw, fallback: ProjectStatus.draft);
}

enum InvitationStatus {
  sent,
  pendingResponse,
  accepted,
  declined,
  expired,
  cancelled;

  static InvitationStatus fromJson(Object? raw) =>
      enumFromJson(values, raw, fallback: InvitationStatus.pendingResponse);
}

enum QuotationStatus {
  draft,
  submitted,
  underReview,
  revisionRequested,
  revised,
  superseded,
  preferred,
  selected,
  rejected,
  notSelected,
  expired,
  withdrawn;

  static QuotationStatus fromJson(Object? raw) =>
      enumFromJson(values, raw, fallback: QuotationStatus.submitted);
}

enum MilestoneStatus {
  planned,
  inProgress,
  reported,
  inspected,
  accepted,
  rejected,
  delayed;

  static MilestoneStatus fromJson(Object? raw) =>
      enumFromJson(values, raw, fallback: MilestoneStatus.planned);
}

enum WorkTaskStatus {
  planned,
  inProgress,
  blocked,
  completed;

  static WorkTaskStatus fromJson(Object? raw) =>
      enumFromJson(values, raw, fallback: WorkTaskStatus.planned);
}

enum ClaimStatus {
  draft,
  submitted,
  clarificationRequested,
  approved,
  rejected,
  paidSent,
  paidAcknowledged,
  disputed;

  static ClaimStatus fromJson(Object? raw) =>
      enumFromJson(values, raw, fallback: ClaimStatus.submitted);
}

enum ClaimCategory {
  milestoneStage,
  materialAdvance,
  workforceSalary,
  machineryExtra;

  static ClaimCategory fromJson(Object? raw) =>
      enumFromJson(values, raw, fallback: ClaimCategory.milestoneStage);
}

enum VariationStatus {
  proposed,
  assessmentPending,
  assessed,
  clarificationRequested,
  approved,
  rejected,
  withdrawn;

  static VariationStatus fromJson(Object? raw) =>
      enumFromJson(values, raw, fallback: VariationStatus.proposed);
}

enum HandoverStatus {
  draft,
  submitted,
  underReview,
  acknowledged,
  returnedForCompletion;

  static HandoverStatus fromJson(Object? raw) =>
      enumFromJson(values, raw, fallback: HandoverStatus.draft);
}

enum DecisionResult {
  pending,
  approved,
  rejected,
  clarificationRequested,
  expired;

  static DecisionResult fromJson(Object? raw) =>
      enumFromJson(values, raw, fallback: DecisionResult.pending);
}

enum DecisionClaimStatus {
  notClaimed,
  claimSubmitted,
  paymentSent,
  paymentReceived;

  static DecisionClaimStatus fromJson(Object? raw) =>
      enumFromJson(values, raw, fallback: DecisionClaimStatus.notClaimed);
}

enum DocumentCategory {
  architectural,
  structural,
  qsBoq,
  mep,
  contracts,
  agreement;

  static DocumentCategory fromJson(Object? raw) =>
      enumFromJson(values, raw, fallback: DocumentCategory.architectural);
}

enum NotificationCategory {
  tender,
  progress,
  finance,
  approvals,
  handover,
  announcement,
  tasks;

  static NotificationCategory fromJson(Object? raw) =>
      enumFromJson(values, raw, fallback: NotificationCategory.progress);
}
