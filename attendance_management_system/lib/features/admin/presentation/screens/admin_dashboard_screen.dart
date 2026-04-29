import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_button.dart';
import '../providers/admin_provider.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(adminProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: () => ref.read(adminProvider.notifier).refreshAll(),
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        displacement: 100,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // ── Admin Bar ──────────────────────────────────────────────
            const _AdminHeader(),

            // ── Dashboard Stats ────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacing20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Workforce Overview',
                        style: AppTypography.headlineSmall),
                    const Gap(AppTheme.spacing16),

                    // Stats Grid
                    _StatsRows(state: state),

                    const Gap(AppTheme.spacing16),

                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            label: 'Review Leave Requests',
                            variant: AppButtonVariant.secondary,
                            onPressed: () =>
                                context.push(AppRoutes.adminLeaveApproval),
                            leadingIcon:
                                const Icon(Icons.fact_check_outlined, size: 20),
                          ),
                        ),
                      ],
                    ),

                    const Gap(AppTheme.spacing32),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Employee Directory',
                            style: AppTypography.headlineSmall),
                        TextButton(
                          onPressed: () => context.push(AppRoutes.employeeList),
                          child: const Text('View All'),
                        ),
                      ],
                    ),
                    const Gap(AppTheme.spacing16),

                    // Employee List
                    if (state.isLoading)
                      const Center(child: CircularProgressIndicator())
                    else
                      ...state.employees
                          .take(5)
                          .map((emp) => _EmployeeCard(employee: emp)),
                    if (state.employees.length > 5) ...[
                      const Gap(8),
                      TextButton.icon(
                        onPressed: () => context.push(AppRoutes.employeeList),
                        icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                        label:
                            Text('View all ${state.employees.length} members'),
                      ),
                    ],

                    const Gap(100),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/admin/settings/location'),
        icon: const Icon(Icons.location_on_rounded),
        label: const Text('Managed Geofences'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
    );
  }
}

// ── Admin Header ──────────────────────────────────────────────────────────

class _AdminHeader extends ConsumerWidget {
  const _AdminHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SliverAppBar(
      expandedHeight: 140,
      pinned: true,
      backgroundColor: AppColors.surface,
      actions: [
        IconButton(
          icon: const Icon(Icons.person_rounded),
          onPressed: () => context.push(AppRoutes.profile),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.all(20),
        title: Text('Admin Console', style: AppTypography.headlineMedium),
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.secondary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Opacity(
            opacity: 0.1,
            child: Icon(Icons.admin_panel_settings,
                size: 200, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

// ── Stats Display ─────────────────────────────────────────────────────────

class _StatsRows extends StatelessWidget {
  final AdminDashboardState state;
  const _StatsRows({required this.state});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Today Present',
                value: state.presentCount.toString(),
                icon: Icons.people_alt_rounded,
                color: AppColors.success,
              ),
            ),
            const Gap(AppTheme.spacing16),
            Expanded(
              child: _StatCard(
                label: 'Total Headcount',
                value: state.totalEmployees.toString(),
                icon: Icons.group_add_rounded,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        const Gap(AppTheme.spacing16),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Attendance Rate',
                value: '${state.attendanceRate}%',
                icon: Icons.trending_up_rounded,
                color: AppColors.accent,
              ),
            ),
            const Gap(AppTheme.spacing16),
            Expanded(
              child: _StatCard(
                label: 'Absentees',
                value: state.absentCount.toString(),
                icon: Icons.person_off_rounded,
                color: AppColors.error,
              ),
            ),
          ],
        ),
      ],
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1);
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacing20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppTheme.radiusXLarge),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const Gap(AppTheme.spacing16),
          Text(value,
              style: AppTypography.displaySmall
                  .copyWith(color: AppColors.textPrimary)),
          Text(label, style: AppTypography.labelSmall),
        ],
      ),
    );
  }
}

// ── Employee Card ──────────────────────────────────────────────────────────

class _EmployeeCard extends ConsumerWidget {
  final dynamic employee;
  const _EmployeeCard({required this.employee});

  void _showRoleDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Update Role for ${employee.firstName}'),
        content: const Text(
            'Do you want to promote this user to Admin or Keep as Employee?'),
        actions: [
          TextButton(
            onPressed: () async {
              await ref
                  .read(adminProvider.notifier)
                  .updateEmployeeRole(employee.id, 'EMPLOYEE');
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Employee'),
          ),
          ElevatedButton(
            onPressed: () async {
              await ref
                  .read(adminProvider.notifier)
                  .updateEmployeeRole(employee.id, 'ADMIN');
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Admin'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return InkWell(
      onTap: () => context.push('/admin/employees/${employee.id}'),
      onLongPress: () => _showRoleDialog(context, ref),
      borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppTheme.spacing12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: AppColors.surfaceVariant,
              child: Text(employee.firstName[0],
                  style: const TextStyle(color: AppColors.primary)),
            ),
            const Gap(16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('${employee.firstName} ${employee.lastName}',
                          style: AppTypography.headlineSmall),
                      if (employee.role == 'ADMIN') ...[
                        const Gap(8),
                        const Icon(Icons.verified_user_rounded,
                            color: AppColors.primary, size: 14),
                      ],
                    ],
                  ),
                  Text(employee.designation ?? 'Team Member',
                      style: AppTypography.labelSmall),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(employee.employeeId, style: AppTypography.bodySmall),
                const Gap(4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: (employee.isActive
                            ? AppColors.success
                            : AppColors.error)
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    employee.isActive ? 'Active' : 'Inactive',
                    style: TextStyle(
                      color: employee.isActive
                          ? AppColors.success
                          : AppColors.error,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
