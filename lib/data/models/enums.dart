/// Shared enum definitions and JSON serialization helpers for Owner entities.
library;

T enumFromJson<T extends Enum>(
  List<T> values,
  Object? raw, {
  required T fallback,
}) {
  if (raw == null) return fallback;
  final normalized = normalizeEnumToken(raw.toString());
  for (final value in values) {
    if (normalizeEnumToken(value.name) == normalized) {
      return value;
    }
  }
  return fallback;
}

String normalizeEnumToken(String input) =>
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

  static ProjectStatus fromJson(Object? raw) {
    if (raw == null) return ProjectStatus.draft;
    return switch (normalizeEnumToken(raw.toString())) {
      'awardpending' || 'agreementpending' => ProjectStatus.awarded,
      'handoverpending' => ProjectStatus.completed,
      'suspended' => ProjectStatus.onHold,
      'archived' => ProjectStatus.handedOver,
      _ => enumFromJson(values, raw, fallback: ProjectStatus.draft),
    };
  }

  String toBackendApiString() {
    return switch (this) {
      ProjectStatus.draft => 'Draft',
      ProjectStatus.tenderReady => 'TenderReady',
      ProjectStatus.directRequest => 'Tendering',
      ProjectStatus.tendering => 'Tendering',
      ProjectStatus.awarded => 'AgreementPending',
      ProjectStatus.active => 'Active',
      ProjectStatus.onHold => 'OnHold',
      ProjectStatus.completed => 'Completed',
      ProjectStatus.handedOver => 'HandedOver',
    };
  }
}

enum InvitationStatus {
  sent,
  pendingResponse,
  accepted,
  declined,
  expired,
  cancelled;

  static InvitationStatus fromJson(Object? raw) {
    if (raw == null) return InvitationStatus.pendingResponse;
    return switch (normalizeEnumToken(raw.toString())) {
      'invited' => InvitationStatus.sent,
      'viewed' => InvitationStatus.pendingResponse,
      'accepted' || 'quotesubmitted' || 'awarded' => InvitationStatus.accepted,
      'declined' => InvitationStatus.declined,
      'withdrawn' || 'cancelled' || 'unsuccessful' => InvitationStatus.cancelled,
      'expired' => InvitationStatus.expired,
      _ => enumFromJson(values, raw, fallback: InvitationStatus.pendingResponse),
    };
  }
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

  static QuotationStatus fromJson(Object? raw) {
    if (raw == null) return QuotationStatus.submitted;
    if (normalizeEnumToken(raw.toString()) == 'clarification') {
      return QuotationStatus.underReview;
    }
    return enumFromJson(values, raw, fallback: QuotationStatus.submitted);
  }
}

enum MilestoneStatus {
  planned,
  inProgress,
  reported,
  inspected,
  accepted,
  rejected,
  delayed;

  static MilestoneStatus fromJson(Object? raw) {
    if (raw == null) return MilestoneStatus.planned;
    return switch (normalizeEnumToken(raw.toString())) {
      'notstarted' => MilestoneStatus.planned,
      'inprogress' => MilestoneStatus.inProgress,
      'underreview' => MilestoneStatus.reported,
      'completedaccepted' => MilestoneStatus.accepted,
      'delayed' => MilestoneStatus.delayed,
      _ => enumFromJson(values, raw, fallback: MilestoneStatus.planned),
    };
  }
}

enum WorkTaskStatus {
  planned,
  inProgress,
  blocked,
  completed;

  static WorkTaskStatus fromJson(Object? raw) {
    if (raw == null) return WorkTaskStatus.planned;
    return switch (normalizeEnumToken(raw.toString())) {
      'planned' => WorkTaskStatus.planned,
      'inprogress' || 'submittedforpmreview' || 'rectifying' =>
        WorkTaskStatus.inProgress,
      'publishedtoowner' || 'owneraccepted' => WorkTaskStatus.completed,
      'defectflagged' || 'blocked' => WorkTaskStatus.blocked,
      _ => enumFromJson(values, raw, fallback: WorkTaskStatus.planned),
    };
  }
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

  static ClaimStatus fromJson(Object? raw) {
    if (raw == null) return ClaimStatus.submitted;
    return switch (normalizeEnumToken(raw.toString())) {
      'ownerreview' => ClaimStatus.submitted,
      'sent' || 'partiallypaid' => ClaimStatus.paidSent,
      'partiallyreconciled' || 'reconciled' => ClaimStatus.paidAcknowledged,
      'cancelled' => ClaimStatus.rejected,
      _ => enumFromJson(values, raw, fallback: ClaimStatus.submitted),
    };
  }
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

  static VariationStatus fromJson(Object? raw) {
    if (raw == null) return VariationStatus.proposed;
    return switch (normalizeEnumToken(raw.toString())) {
      'draft' => VariationStatus.proposed,
      'pendingreview' => VariationStatus.assessed,
      'clarificationrequested' => VariationStatus.clarificationRequested,
      'approved' => VariationStatus.approved,
      'rejected' => VariationStatus.rejected,
      'cancelled' => VariationStatus.withdrawn,
      _ => enumFromJson(values, raw, fallback: VariationStatus.proposed),
    };
  }
}

enum HandoverStatus {
  draft,
  submitted,
  underReview,
  acknowledged,
  returnedForCompletion;

  static HandoverStatus fromJson(Object? raw) {
    if (raw == null) return HandoverStatus.draft;
    return switch (normalizeEnumToken(raw.toString())) {
      'draft' => HandoverStatus.draft,
      'publishedpendingowner' => HandoverStatus.submitted,
      'returnedforrectification' => HandoverStatus.returnedForCompletion,
      'acknowledgedcompleted' => HandoverStatus.acknowledged,
      _ => enumFromJson(values, raw, fallback: HandoverStatus.draft),
    };
  }
}

enum DecisionResult {
  pending,
  approved,
  rejected,
  clarificationRequested,
  expired;

  static DecisionResult fromJson(Object? raw) {
    if (raw == null) return DecisionResult.pending;
    return switch (normalizeEnumToken(raw.toString())) {
      'pendingownerselection' || 'pending' => DecisionResult.pending,
      'selected' || 'approved' => DecisionResult.approved,
      'clarificationrequested' => DecisionResult.clarificationRequested,
      'rejected' => DecisionResult.rejected,
      'cancelled' || 'expired' => DecisionResult.expired,
      _ => enumFromJson(values, raw, fallback: DecisionResult.pending),
    };
  }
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

  static DocumentCategory fromJson(Object? raw) {
    if (raw == null) return DocumentCategory.architectural;
    return switch (normalizeEnumToken(raw.toString())) {
      'architecturaldrawing' => DocumentCategory.architectural,
      'structuralcalculation' => DocumentCategory.structural,
      'mepplan' => DocumentCategory.mep,
      'qsboq' => DocumentCategory.qsBoq,
      'contractagreement' => DocumentCategory.agreement,
      'municipalpermit' || 'safetymanual' || 'other' =>
        DocumentCategory.contracts,
      _ => enumFromJson(values, raw, fallback: DocumentCategory.architectural),
    };
  }

  String toBackendQueryValue() {
    return switch (this) {
      DocumentCategory.architectural => 'ArchitecturalDrawing',
      DocumentCategory.structural => 'StructuralCalculation',
      DocumentCategory.mep => 'MEPPlan',
      DocumentCategory.qsBoq => 'QsBoq',
      DocumentCategory.agreement => 'ContractAgreement',
      DocumentCategory.contracts => 'Other',
    };
  }
}

enum NotificationCategory {
  tender,
  progress,
  finance,
  approvals,
  handover,
  announcement,
  tasks;

  static NotificationCategory fromJson(Object? raw) {
    if (raw == null) return NotificationCategory.progress;
    return switch (normalizeEnumToken(raw.toString())) {
      'milestone' => NotificationCategory.progress,
      'claim' || 'payment' => NotificationCategory.finance,
      'variation' ||
      'document' ||
      'dispute' ||
      'decision' => NotificationCategory.approvals,
      'handover' || 'review' => NotificationCategory.handover,
      'governance' || 'announcement' => NotificationCategory.announcement,
      'message' || 'task' => NotificationCategory.tasks,
      _ => enumFromJson(values, raw, fallback: NotificationCategory.progress),
    };
  }

  String toBackendQueryValue() {
    return switch (this) {
      NotificationCategory.tender => 'Announcement',
      NotificationCategory.progress => 'Milestone',
      NotificationCategory.finance => 'Claim',
      NotificationCategory.approvals => 'Variation',
      NotificationCategory.handover => 'Handover',
      NotificationCategory.announcement => 'Announcement',
      NotificationCategory.tasks => 'Task',
    };
  }
}
