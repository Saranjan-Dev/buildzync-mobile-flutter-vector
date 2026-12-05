import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/document.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/milestone.dart';
import '../../../data/repositories/finance_repository.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../../data/repositories/workspace_repository.dart';

final workspaceSummaryProvider =
    FutureProvider.family<ProjectWorkspaceSummary, String>((ref, projectId) {
      return ref
          .watch(workspaceRepositoryProvider)
          .getWorkspaceSummary(projectId);
    });

final projectMilestonesProvider =
    FutureProvider.family<List<Milestone>, String>((ref, projectId) {
      return ref
          .watch(milestoneRepositoryProvider)
          .getMilestonesForProject(projectId);
    });

final projectFinanceSummaryProvider =
    FutureProvider.family<ProjectFinanceSummary, String>((ref, projectId) {
      return ref
          .watch(financeRepositoryProvider)
          .getFinanceSummary(projectId);
    });

typedef DocumentFilterQuery = ({String projectId, DocumentCategory? category});

final projectDocumentsProvider =
    FutureProvider.family<List<ProjectDocument>, DocumentFilterQuery>((
      ref,
      query,
    ) {
      return ref
          .watch(documentRepositoryProvider)
          .getDocumentsForProject(query.projectId, category: query.category);
    });

final projectDailyReportsProvider =
    FutureProvider.family<List<DailySiteReport>, String>((ref, projectId) {
      return ref.watch(milestoneRepositoryProvider).getDailyReports(projectId);
    });
