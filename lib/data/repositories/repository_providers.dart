import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import 'agreement_repository.dart';
import 'api_agreement_repository.dart';
import 'api_contractor_repository.dart';
import 'api_document_repository.dart';
import 'api_finance_repository.dart';
import 'api_milestone_repository.dart';
import 'api_project_repository.dart';
import 'api_quotation_repository.dart';
import 'api_tender_repository.dart';
import 'api_workspace_repository.dart';
import 'contractor_repository.dart';
import 'document_repository.dart';
import 'finance_repository.dart';
import 'in_memory_agreement_repository.dart';
import 'in_memory_contractor_repository.dart';
import 'in_memory_document_repository.dart';
import 'in_memory_finance_repository.dart';
import 'in_memory_milestone_repository.dart';
import 'in_memory_owner_store.dart';
import 'in_memory_project_repository.dart';
import 'in_memory_quotation_repository.dart';
import 'in_memory_tender_repository.dart';
import 'in_memory_workspace_repository.dart';
import 'milestone_repository.dart';
import 'project_repository.dart';
import 'quotation_repository.dart';
import 'tender_repository.dart';
import 'workspace_repository.dart';

/// Toggle via `--dart-define=USE_LIVE_OWNER_API=true` (or change the default
/// to `true`) to swap the temporary in-memory repositories for the .NET API
/// backend in 1 line.
const bool useLiveOwnerApi = bool.fromEnvironment(
  'USE_LIVE_OWNER_API',
  defaultValue: false,
);

/// Shared in-memory store instance for local development & tests.
final inMemoryOwnerStoreProvider = Provider<InMemoryOwnerStore>((ref) {
  return InMemoryOwnerStore();
});

final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
  if (useLiveOwnerApi) {
    return ApiProjectRepository(ref.watch(apiClientProvider));
  }
  return InMemoryProjectRepository(ref.watch(inMemoryOwnerStoreProvider));
});

final contractorRepositoryProvider = Provider<ContractorRepository>((ref) {
  if (useLiveOwnerApi) {
    return ApiContractorRepository(ref.watch(apiClientProvider));
  }
  return InMemoryContractorRepository(ref.watch(inMemoryOwnerStoreProvider));
});

final tenderRepositoryProvider = Provider<TenderRepository>((ref) {
  if (useLiveOwnerApi) {
    return ApiTenderRepository(ref.watch(apiClientProvider));
  }
  return InMemoryTenderRepository(ref.watch(inMemoryOwnerStoreProvider));
});

final quotationRepositoryProvider = Provider<QuotationRepository>((ref) {
  if (useLiveOwnerApi) {
    return ApiQuotationRepository(ref.watch(apiClientProvider));
  }
  return InMemoryQuotationRepository(ref.watch(inMemoryOwnerStoreProvider));
});

final agreementRepositoryProvider = Provider<AgreementRepository>((ref) {
  if (useLiveOwnerApi) {
    return ApiAgreementRepository(ref.watch(apiClientProvider));
  }
  return InMemoryAgreementRepository(ref.watch(inMemoryOwnerStoreProvider));
});

final workspaceRepositoryProvider = Provider<WorkspaceRepository>((ref) {
  if (useLiveOwnerApi) {
    return ApiWorkspaceRepository(ref.watch(apiClientProvider));
  }
  return InMemoryWorkspaceRepository(ref.watch(inMemoryOwnerStoreProvider));
});

final milestoneRepositoryProvider = Provider<MilestoneRepository>((ref) {
  if (useLiveOwnerApi) {
    return ApiMilestoneRepository(ref.watch(apiClientProvider));
  }
  return InMemoryMilestoneRepository(ref.watch(inMemoryOwnerStoreProvider));
});

final financeRepositoryProvider = Provider<FinanceRepository>((ref) {
  if (useLiveOwnerApi) {
    return ApiFinanceRepository(ref.watch(apiClientProvider));
  }
  return InMemoryFinanceRepository(ref.watch(inMemoryOwnerStoreProvider));
});

final documentRepositoryProvider = Provider<DocumentRepository>((ref) {
  if (useLiveOwnerApi) {
    return ApiDocumentRepository(ref.watch(apiClientProvider));
  }
  return InMemoryDocumentRepository(ref.watch(inMemoryOwnerStoreProvider));
});
