import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/enums.dart';

/// Semantic status badge aligned to BuildZync Owner design tokens.
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.foregroundColor,
    required this.backgroundColor,
    this.borderColor,
    this.icon,
  });

  final String label;
  final Color foregroundColor;
  final Color backgroundColor;
  final Color? borderColor;
  final IconData? icon;

  factory StatusPill.forProjectStatus(ProjectStatus status, {Key? key}) {
    return switch (status) {
      ProjectStatus.draft => StatusPill(
        key: key,
        label: 'Draft',
        foregroundColor: AppColors.textSecondary,
        backgroundColor: AppColors.neutralLight,
        borderColor: AppColors.cardBorder,
      ),
      ProjectStatus.tenderReady => StatusPill(
        key: key,
        label: 'Tender Ready',
        foregroundColor: AppColors.info,
        backgroundColor: AppColors.infoLight,
        borderColor: AppColors.info.withValues(alpha: 0.3),
      ),
      ProjectStatus.directRequest => StatusPill(
        key: key,
        label: 'Direct Request',
        foregroundColor: AppColors.primaryDark,
        backgroundColor: AppColors.primaryLight,
        borderColor: AppColors.primary.withValues(alpha: 0.3),
      ),
      ProjectStatus.tendering => StatusPill(
        key: key,
        label: 'Tendering',
        foregroundColor: AppColors.primaryDark,
        backgroundColor: AppColors.primaryLight,
        borderColor: AppColors.primary.withValues(alpha: 0.3),
      ),
      ProjectStatus.awarded => StatusPill(
        key: key,
        label: 'Agreement Pending',
        foregroundColor: AppColors.warning,
        backgroundColor: AppColors.warningLight,
        borderColor: AppColors.warningBorder,
      ),
      ProjectStatus.active => StatusPill(
        key: key,
        label: 'Active',
        foregroundColor: AppColors.successBadgeText,
        backgroundColor: AppColors.successLight,
        borderColor: AppColors.success.withValues(alpha: 0.35),
      ),
      ProjectStatus.onHold => StatusPill(
        key: key,
        label: 'On Hold',
        foregroundColor: AppColors.warning,
        backgroundColor: AppColors.warningLight,
        borderColor: AppColors.warningBorder,
      ),
      ProjectStatus.completed => StatusPill(
        key: key,
        label: 'Completed',
        foregroundColor: AppColors.successBadgeText,
        backgroundColor: AppColors.successLight,
        borderColor: AppColors.success.withValues(alpha: 0.35),
      ),
      ProjectStatus.handedOver => StatusPill(
        key: key,
        label: 'Handed Over',
        foregroundColor: AppColors.navy,
        backgroundColor: AppColors.infoLight,
        borderColor: AppColors.info.withValues(alpha: 0.3),
      ),
    };
  }

  factory StatusPill.forInvitationStatus(
    InvitationStatus status, {
    Key? key,
    bool hasSubmittedQuote = false,
  }) {
    if (hasSubmittedQuote &&
        (status == InvitationStatus.accepted ||
            status == InvitationStatus.sent ||
            status == InvitationStatus.pendingResponse)) {
      return StatusPill(
        key: key,
        label: 'Quote Submitted',
        foregroundColor: AppColors.successBadgeText,
        backgroundColor: AppColors.successLight,
        borderColor: AppColors.success.withValues(alpha: 0.35),
        icon: Icons.description_outlined,
      );
    }

    return switch (status) {
      InvitationStatus.sent || InvitationStatus.pendingResponse => StatusPill(
        key: key,
        label: 'Pending Response',
        foregroundColor: AppColors.warning,
        backgroundColor: AppColors.warningLight,
        borderColor: AppColors.warningBorder,
      ),
      InvitationStatus.accepted => StatusPill(
        key: key,
        label: 'Accepted · Preparing Quote',
        foregroundColor: AppColors.info,
        backgroundColor: AppColors.infoLight,
        borderColor: AppColors.info.withValues(alpha: 0.3),
      ),
      InvitationStatus.declined => StatusPill(
        key: key,
        label: 'Declined',
        foregroundColor: AppColors.error,
        backgroundColor: AppColors.errorLight,
        borderColor: AppColors.error.withValues(alpha: 0.3),
      ),
      InvitationStatus.expired => StatusPill(
        key: key,
        label: 'Expired',
        foregroundColor: AppColors.textSecondary,
        backgroundColor: AppColors.neutralLight,
        borderColor: AppColors.cardBorder,
      ),
      InvitationStatus.cancelled => StatusPill(
        key: key,
        label: 'Cancelled',
        foregroundColor: AppColors.error,
        backgroundColor: AppColors.errorLight,
        borderColor: AppColors.error.withValues(alpha: 0.3),
      ),
    };
  }

  factory StatusPill.forQuotationStatus(QuotationStatus status, {Key? key}) {
    return switch (status) {
      QuotationStatus.draft => StatusPill(
        key: key,
        label: 'Draft',
        foregroundColor: AppColors.textSecondary,
        backgroundColor: AppColors.neutralLight,
        borderColor: AppColors.cardBorder,
      ),
      QuotationStatus.submitted => StatusPill(
        key: key,
        label: 'Submitted',
        foregroundColor: AppColors.info,
        backgroundColor: AppColors.infoLight,
        borderColor: AppColors.info.withValues(alpha: 0.3),
      ),
      QuotationStatus.underReview => StatusPill(
        key: key,
        label: 'Under Review',
        foregroundColor: AppColors.primaryDark,
        backgroundColor: AppColors.primaryLight,
        borderColor: AppColors.primary.withValues(alpha: 0.3),
      ),
      QuotationStatus.revisionRequested => StatusPill(
        key: key,
        label: 'Revision Requested',
        foregroundColor: AppColors.warning,
        backgroundColor: AppColors.warningLight,
        borderColor: AppColors.warningBorder,
      ),
      QuotationStatus.revised => StatusPill(
        key: key,
        label: 'Revised',
        foregroundColor: AppColors.info,
        backgroundColor: AppColors.infoLight,
        borderColor: AppColors.info.withValues(alpha: 0.3),
      ),
      QuotationStatus.superseded => StatusPill(
        key: key,
        label: 'Superseded',
        foregroundColor: AppColors.textSecondary,
        backgroundColor: AppColors.neutralLight,
        borderColor: AppColors.cardBorder,
      ),
      QuotationStatus.preferred => StatusPill(
        key: key,
        label: 'Shortlisted',
        foregroundColor: AppColors.primaryDark,
        backgroundColor: AppColors.primaryLight,
        borderColor: AppColors.primary.withValues(alpha: 0.3),
      ),
      QuotationStatus.selected => StatusPill(
        key: key,
        label: 'Selected (Awarded)',
        foregroundColor: AppColors.successBadgeText,
        backgroundColor: AppColors.successLight,
        borderColor: AppColors.success.withValues(alpha: 0.35),
      ),
      QuotationStatus.rejected => StatusPill(
        key: key,
        label: 'Rejected',
        foregroundColor: AppColors.error,
        backgroundColor: AppColors.errorLight,
        borderColor: AppColors.error.withValues(alpha: 0.3),
      ),
      QuotationStatus.notSelected => StatusPill(
        key: key,
        label: 'Not Selected',
        foregroundColor: AppColors.textSecondary,
        backgroundColor: AppColors.neutralLight,
        borderColor: AppColors.cardBorder,
      ),
      QuotationStatus.expired => StatusPill(
        key: key,
        label: 'Expired',
        foregroundColor: AppColors.textSecondary,
        backgroundColor: AppColors.neutralLight,
        borderColor: AppColors.cardBorder,
      ),
      QuotationStatus.withdrawn => StatusPill(
        key: key,
        label: 'Withdrawn',
        foregroundColor: AppColors.error,
        backgroundColor: AppColors.errorLight,
        borderColor: AppColors.error.withValues(alpha: 0.3),
      ),
    };
  }

  factory StatusPill.forMilestoneStatus(MilestoneStatus status, {Key? key}) {
    return switch (status) {
      MilestoneStatus.planned => StatusPill(
        key: key,
        label: 'Planned',
        foregroundColor: AppColors.textSecondary,
        backgroundColor: AppColors.neutralLight,
        borderColor: AppColors.cardBorder,
      ),
      MilestoneStatus.inProgress => StatusPill(
        key: key,
        label: 'In Progress',
        foregroundColor: AppColors.info,
        backgroundColor: AppColors.infoLight,
        borderColor: AppColors.info.withValues(alpha: 0.3),
      ),
      MilestoneStatus.reported => StatusPill(
        key: key,
        label: 'Ready for Verification',
        foregroundColor: AppColors.primaryDark,
        backgroundColor: AppColors.primaryLight,
        borderColor: AppColors.primary.withValues(alpha: 0.35),
      ),
      MilestoneStatus.inspected => StatusPill(
        key: key,
        label: 'Inspected',
        foregroundColor: AppColors.warning,
        backgroundColor: AppColors.warningLight,
        borderColor: AppColors.warningBorder,
      ),
      MilestoneStatus.accepted => StatusPill(
        key: key,
        label: 'Accepted',
        foregroundColor: AppColors.successBadgeText,
        backgroundColor: AppColors.successLight,
        borderColor: AppColors.success.withValues(alpha: 0.35),
        icon: Icons.verified_outlined,
      ),
      MilestoneStatus.rejected => StatusPill(
        key: key,
        label: 'Rejected',
        foregroundColor: AppColors.error,
        backgroundColor: AppColors.errorLight,
        borderColor: AppColors.error.withValues(alpha: 0.3),
      ),
      MilestoneStatus.delayed => StatusPill(
        key: key,
        label: 'Delayed',
        foregroundColor: AppColors.warning,
        backgroundColor: AppColors.warningLight,
        borderColor: AppColors.warningBorder,
      ),
    };
  }

  factory StatusPill.forClaimStatus(ClaimStatus status, {Key? key}) {
    return switch (status) {
      ClaimStatus.draft => StatusPill(
        key: key,
        label: 'Draft',
        foregroundColor: AppColors.textSecondary,
        backgroundColor: AppColors.neutralLight,
        borderColor: AppColors.cardBorder,
      ),
      ClaimStatus.submitted => StatusPill(
        key: key,
        label: 'Pending Approval',
        foregroundColor: AppColors.primaryDark,
        backgroundColor: AppColors.primaryLight,
        borderColor: AppColors.primary.withValues(alpha: 0.35),
      ),
      ClaimStatus.clarificationRequested => StatusPill(
        key: key,
        label: 'Clarification Needed',
        foregroundColor: AppColors.warning,
        backgroundColor: AppColors.warningLight,
        borderColor: AppColors.warningBorder,
      ),
      ClaimStatus.approved => StatusPill(
        key: key,
        label: 'Approved · Awaiting Transfer',
        foregroundColor: AppColors.info,
        backgroundColor: AppColors.infoLight,
        borderColor: AppColors.info.withValues(alpha: 0.3),
      ),
      ClaimStatus.rejected => StatusPill(
        key: key,
        label: 'Rejected',
        foregroundColor: AppColors.error,
        backgroundColor: AppColors.errorLight,
        borderColor: AppColors.error.withValues(alpha: 0.3),
      ),
      ClaimStatus.paidSent => StatusPill(
        key: key,
        label: 'Payment Sent · Pending Verification',
        foregroundColor: AppColors.warning,
        backgroundColor: AppColors.warningLight,
        borderColor: AppColors.warningBorder,
      ),
      ClaimStatus.paidAcknowledged => StatusPill(
        key: key,
        label: 'Paid & Verified',
        foregroundColor: AppColors.successBadgeText,
        backgroundColor: AppColors.successLight,
        borderColor: AppColors.success.withValues(alpha: 0.35),
        icon: Icons.check_circle_outline_rounded,
      ),
      ClaimStatus.disputed => StatusPill(
        key: key,
        label: 'Disputed',
        foregroundColor: AppColors.error,
        backgroundColor: AppColors.errorLight,
        borderColor: AppColors.error.withValues(alpha: 0.3),
      ),
    };
  }

  factory StatusPill.forWorkTaskStatus(WorkTaskStatus status, {Key? key}) {
    return switch (status) {
      WorkTaskStatus.planned => StatusPill(
        key: key,
        label: 'Planned',
        foregroundColor: AppColors.textSecondary,
        backgroundColor: AppColors.neutralLight,
        borderColor: AppColors.cardBorder,
      ),
      WorkTaskStatus.inProgress => StatusPill(
        key: key,
        label: 'In Progress',
        foregroundColor: AppColors.info,
        backgroundColor: AppColors.infoLight,
        borderColor: AppColors.info.withValues(alpha: 0.3),
      ),
      WorkTaskStatus.blocked => StatusPill(
        key: key,
        label: 'Blocked',
        foregroundColor: AppColors.error,
        backgroundColor: AppColors.errorLight,
        borderColor: AppColors.error.withValues(alpha: 0.3),
      ),
      WorkTaskStatus.completed => StatusPill(
        key: key,
        label: 'Completed',
        foregroundColor: AppColors.successBadgeText,
        backgroundColor: AppColors.successLight,
        borderColor: AppColors.success.withValues(alpha: 0.35),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space12,
        vertical: AppTokens.space4,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppTokens.radiusFull),
        border: Border.all(
          color: borderColor ?? foregroundColor.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: foregroundColor),
            const SizedBox(width: AppTokens.space4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.badge.copyWith(color: foregroundColor),
            ),
          ),
        ],
      ),
    );
  }
}
