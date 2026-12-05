import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/agreement.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../dashboard/application/dashboard_provider.dart';
import '../../projects/application/projects_provider.dart';

typedef AgreementQuery = ({String projectId, String? quotationId});

final agreementDetailProvider = FutureProvider.family<Agreement, AgreementQuery>(
  (ref, query) {
    return ref
        .watch(agreementRepositoryProvider)
        .getOrPrepareAgreement(
          projectId: query.projectId,
          quotationId: query.quotationId,
        );
  },
);

final class AgreementActionsNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<Agreement> confirmAsOwner({
    required String projectId,
    required String agreementId,
    required int expectedVersion,
    String? quotationId,
  }) async {
    final updated = await ref
        .read(agreementRepositoryProvider)
        .confirmAgreementAsOwner(
          projectId: projectId,
          agreementId: agreementId,
          expectedVersion: expectedVersion,
        );
    _invalidate(projectId, quotationId);
    return updated;
  }

  Future<Agreement> returnForAmendment({
    required String projectId,
    required String agreementId,
    required String reason,
    required int expectedVersion,
    String? quotationId,
  }) async {
    final updated = await ref
        .read(agreementRepositoryProvider)
        .returnAgreementForAmendment(
          projectId: projectId,
          agreementId: agreementId,
          reason: reason,
          expectedVersion: expectedVersion,
        );
    _invalidate(projectId, quotationId);
    return updated;
  }

  void _invalidate(String projectId, String? quotationId) {
    ref.invalidate(
      agreementDetailProvider((projectId: projectId, quotationId: quotationId)),
    );
    ref.invalidate(
      agreementDetailProvider((projectId: projectId, quotationId: null)),
    );
    ref.invalidate(projectsListProvider);
    ref.invalidate(projectDetailProvider(projectId));
    ref.invalidate(dashboardProvider);
  }
}

final agreementActionsProvider =
    NotifierProvider<AgreementActionsNotifier, void>(
      AgreementActionsNotifier.new,
    );
