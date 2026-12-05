import '../models/agreement.dart';

/// Repository contract for Contract Agreement Review & Dual Confirmation (`OWN-SCR-017`).
abstract interface class AgreementRepository {
  /// Loads the active agreement for [projectId], or prepares one from
  /// [quotationId] when navigating from Quotation Selection.
  Future<Agreement> getOrPrepareAgreement({
    required String projectId,
    String? quotationId,
  });

  /// Records the Owner's immutable digital confirmation on the exact agreement version.
  ///
  /// Per `T06` / `OWN-UC-023`, the project transitions to `ACTIVE` ONLY when
  /// both Owner and Contractor have confirmed the same agreement version.
  Future<Agreement> confirmAgreementAsOwner({
    required String projectId,
    required String agreementId,
    required int expectedVersion,
  });

  /// Returns the agreement for amendment with a mandatory [reason], creating a
  /// new version and resetting any superseded confirmations.
  Future<Agreement> returnAgreementForAmendment({
    required String projectId,
    required String agreementId,
    required String reason,
    required int expectedVersion,
  });
}
