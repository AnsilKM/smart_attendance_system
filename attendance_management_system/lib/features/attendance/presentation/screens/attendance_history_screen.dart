import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:gap/gap.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../providers/attendance_provider.dart';
import '../../domain/entities/attendance_entity.dart';

class AttendanceHistoryScreen extends ConsumerWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attendanceState = ref.watch(attendanceProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            if (attendanceState.isLoading)
              const LinearProgressIndicator(
                backgroundColor: Colors.transparent,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                minHeight: 2,
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.read(attendanceProvider.notifier).getHistory(),
                backgroundColor: AppColors.surface,
                color: AppColors.primary,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics()),
                  slivers: [
                    // ── Header Analysis ─────────────────────────────────────
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.analytics_outlined,
                                  color: AppColors.primary, size: 20),
                            ),
                            const Gap(12),
                            Text('Shift Analysis',
                                style: AppTypography.headlineSmall
                                    .copyWith(fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                    ),

                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: _AnalysisGrid(history: attendanceState.history),
                      ),
                    ),

                    const SliverToBoxAdapter(child: Gap(30)),

                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text('SHIFT TIMELINE',
                            style: AppTypography.overline
                                .copyWith(color: AppColors.textHint)),
                      ),
                    ),
                    const SliverToBoxAdapter(child: Gap(16)),

                    if (attendanceState.history.isEmpty)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.all(40),
                            child: Text('No shift data available.',
                                style: TextStyle(color: AppColors.textHint, fontSize: 12)),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 110),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              return _TimelineItem(
                                item: attendanceState.history[index],
                                isLast: index == attendanceState.history.length - 1,
                              )
                              .animate()
                              .fadeIn(delay: (index * 50).ms)
                              .slideX(begin: 0.05);
                            },
                            childCount: attendanceState.history.length,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnalysisGrid extends StatelessWidget {
  final List<AttendanceEntity> history;

  const _AnalysisGrid({required this.history});

  @override
  Widget build(BuildContext context) {
    final int presentCount = history.where((e) => e.status == 'PRESENT').length;
    final int lateCount = history.where((e) => e.status == 'LATE').length;
    final int totalDays = history.length;
    final int presenceRatio =
        totalDays > 0 ? (presentCount / totalDays * 100).toInt() : 100;

    return Row(
      children: [
        Expanded(
          flex: 2,
          child: _AnalysisCard(
            label: 'Total Presence',
            value: presentCount.toString(),
            percentage: '$presenceRatio%',
            icon: Icons.check_circle_rounded,
            color: AppColors.primary,
          ),
        ),
        const Gap(16),
        Expanded(
          flex: 1,
          child: _AnalysisCard(
            label: 'Late',
            value: lateCount.toString(),
            icon: Icons.access_time_filled_rounded,
            color: AppColors.warning,
            isCompact: true,
          ),
        ),
      ],
    );
  }
}

class _AnalysisCard extends StatelessWidget {
  final String label;
  final String value;
  final String? percentage;
  final IconData icon;
  final Color color;
  final bool isCompact;

  const _AnalysisCard({
    required this.label,
    required this.value,
    this.percentage,
    required this.icon,
    required this.color,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const Gap(12),
          Text(value,
              style: AppTypography.displaySmall
                  .copyWith(fontSize: 28, fontWeight: FontWeight.w800)),
          const Gap(4),
          Row(
            children: [
              Expanded(
                  child: Text(label,
                      style: AppTypography.labelSmall
                          .copyWith(fontSize: 9, color: AppColors.textHint))),
              if (percentage != null)
                Text(percentage!,
                    style: AppTypography.labelSmall.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.bold,
                        fontSize: 9)),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final AttendanceEntity item;
  final bool isLast;

  const _TimelineItem({required this.item, required this.isLast});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        children: [
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.background,
                  border: Border.all(
                      color: (item.status == 'PRESENT'
                              ? AppColors.primary
                              : AppColors.error)
                          .withValues(alpha: 1.0),
                      width: 2),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 1,
                    color: AppColors.border,
                  ),
                ),
            ],
          ),
          const Gap(20),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border, width: 0.5),
              ),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(DateFormat('EEE, MMM dd').format(item.date),
                          style: AppTypography.labelMedium
                              .copyWith(color: AppColors.textPrimary)),
                      const Gap(4),
                      Text(
                        '${item.checkInTime != null ? DateFormat('hh:mm a').format(item.checkInTime!) : '--'} - ${item.checkOutTime != null ? DateFormat('hh:mm a').format(item.checkOutTime!) : '--'}',
                        style: AppTypography.labelSmall.copyWith(
                            color: AppColors.textSecondary, fontSize: 10),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('${item.workingHours?.toStringAsFixed(1) ?? "0.0"} HRS',
                          style: AppTypography.labelSmall.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                              fontSize: 10)),
                      Text(item.status,
                          style: TextStyle(
                              color: item.status == 'PRESENT'
                                  ? AppColors.success
                                  : AppColors.error,
                              fontSize: 9,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
