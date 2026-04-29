import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../leave/presentation/providers/leave_provider.dart';

class AdminLeaveReviewScreen extends ConsumerStatefulWidget {
  const AdminLeaveReviewScreen({super.key});

  @override
  ConsumerState<AdminLeaveReviewScreen> createState() => _AdminLeaveReviewScreenState();
}

class _AdminLeaveReviewScreenState extends ConsumerState<AdminLeaveReviewScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(leaveProvider.notifier).getPendingLeaves());
  }

  void _showReviewSheet(BuildContext context, dynamic leave) {
    final noteController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: 24, left: 24, right: 24,
        ),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Review Request', style: AppTypography.headlineMedium),
            const Gap(AppTheme.spacing8),
            Text('${leave.employeeName} (${leave.type})', style: AppTypography.bodyMedium),
            const Gap(AppTheme.spacing20),
            
            AppTextField(
              label: 'Admin Note (Optional)',
              controller: noteController,
            ),
            const Gap(AppTheme.spacing32),
            
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Reject',
                    variant: AppButtonVariant.danger,
                    onPressed: () async {
                      final success = await ref.read(leaveProvider.notifier).reviewLeave(
                        leave.id,
                        'REJECTED',
                        note: noteController.text,
                      );
                      if (success && context.mounted) Navigator.pop(context);
                    },
                  ),
                ),
                const Gap(16),
                Expanded(
                  child: AppButton(
                    label: 'Approve',
                    variant: AppButtonVariant.primary,
                    onPressed: () async {
                      final success = await ref.read(leaveProvider.notifier).reviewLeave(
                        leave.id,
                        'APPROVED',
                        note: noteController.text,
                      );
                      if (success && context.mounted) Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
            const Gap(AppTheme.spacing32),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(leaveProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Pending Leave Requests')),
      body: state.isLoading && state.pendingLeaves.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : state.pendingLeaves.isEmpty
              ? Center(child: Text('All caught up! No pending requests.', style: AppTypography.bodyMedium))
              : ListView.separated(
                  padding: const EdgeInsets.all(AppTheme.spacing20),
                  itemCount: state.pendingLeaves.length,
                  separatorBuilder: (_, __) => const Gap(AppTheme.spacing16),
                  itemBuilder: (context, index) {
                    final leave = state.pendingLeaves[index];
                    return GestureDetector(
                      onTap: () => _showReviewSheet(context, leave),
                      child: Container(
                        padding: const EdgeInsets.all(AppTheme.spacing20),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                          border: Border.all(color: AppColors.border, width: 0.5),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('${leave.employeeName}', style: AppTypography.headlineSmall),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.accent.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(leave.status, style: AppTypography.labelSmall.copyWith(color: AppColors.accent)),
                                ),
                              ],
                            ),
                            const Gap(AppTheme.spacing16),
                            Text(
                              '${DateFormat('MMM d').format(leave.startDate)}  —  ${DateFormat('MMM d, yyyy').format(leave.endDate)} (${leave.totalDays} days)',
                              style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
                            ),
                            const Gap(8),
                            Text('Type: ${leave.type}', style: AppTypography.labelSmall),
                            const Gap(8),
                            Text('Reason:', style: AppTypography.labelSmall.copyWith(color: AppColors.textSecondary)),
                            Text(leave.reason, style: AppTypography.bodyMedium),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
