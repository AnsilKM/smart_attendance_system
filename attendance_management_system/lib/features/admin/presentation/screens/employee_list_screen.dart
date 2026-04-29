import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/admin_provider.dart';
import '../../../auth/domain/entities/user_entity.dart';

class EmployeeListScreen extends ConsumerStatefulWidget {
  const EmployeeListScreen({super.key});

  @override
  ConsumerState<EmployeeListScreen> createState() => _EmployeeListScreenState();
}

class _EmployeeListScreenState extends ConsumerState<EmployeeListScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _filter = 'All'; // All, Active, Inactive, Admin

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<UserEntity> _applyFilter(List<UserEntity> employees) {
    var list = employees.where((e) {
      final name = '${e.firstName} ${e.lastName}'.toLowerCase();
      final dept = (e.department ?? '').toLowerCase();
      final q = _searchQuery.toLowerCase();
      return name.contains(q) || dept.contains(q) || e.employeeId.toLowerCase().contains(q);
    }).toList();

    switch (_filter) {
      case 'Active': return list.where((e) => e.isActive).toList();
      case 'Inactive': return list.where((e) => !e.isActive).toList();
      case 'Admin': return list.where((e) => e.role == 'ADMIN').toList();
      default: return list;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(adminProvider);
    final filtered = _applyFilter(state.employees);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text('Team Members', style: AppTypography.headlineMedium),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.read(adminProvider.notifier).getEmployees(),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Search Bar ─────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _searchQuery = v),
              style: AppTypography.bodyMedium,
              decoration: InputDecoration(
                hintText: 'Search by name, dept, ID…',
                hintStyle: AppTypography.bodySmall.copyWith(color: AppColors.textHint),
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: AppColors.card,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  borderSide: const BorderSide(color: AppColors.border, width: 0.5),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  borderSide: const BorderSide(color: AppColors.border, width: 0.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  borderSide: const BorderSide(color: AppColors.primary, width: 1),
                ),
              ),
            ),
          ).animate().fadeIn().slideY(begin: -0.1),

          // ── Filter Chips ────────────────────────────────────────────
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: ['All', 'Active', 'Inactive', 'Admin'].map((label) {
                final selected = _filter == label;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(label),
                    selected: selected,
                    onSelected: (_) => setState(() => _filter = label),
                    selectedColor: AppColors.primary.withValues(alpha: 0.2),
                    checkmarkColor: AppColors.primary,
                    labelStyle: AppTypography.labelSmall.copyWith(
                      color: selected ? AppColors.primary : AppColors.textSecondary,
                    ),
                    backgroundColor: AppColors.card,
                    side: BorderSide(
                      color: selected ? AppColors.primary : AppColors.border,
                      width: 0.5,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // ── Count ──────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Row(
              children: [
                Text(
                  '${filtered.length} member${filtered.length == 1 ? '' : 's'}',
                  style: AppTypography.labelSmall,
                ),
              ],
            ),
          ),

          // ── List ───────────────────────────────────────────────────
          Expanded(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.people_outline, size: 64, color: AppColors.textHint),
                            const Gap(16),
                            Text('No members found', style: AppTypography.bodyMedium.copyWith(color: AppColors.textHint)),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => ref.read(adminProvider.notifier).getEmployees(),
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) => const Gap(10),
                          itemBuilder: (context, index) =>
                              _EmployeeListTile(employee: filtered[index])
                                  .animate(delay: (index * 40).ms)
                                  .fadeIn()
                                  .slideX(begin: 0.05),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _EmployeeListTile extends StatelessWidget {
  final UserEntity employee;
  const _EmployeeListTile({required this.employee});

  @override
  Widget build(BuildContext context) {
    final initials = '${employee.firstName[0]}${employee.lastName.isNotEmpty ? employee.lastName[0] : ''}';
    return InkWell(
      onTap: () => context.push('/admin/employees/${employee.id}'),
      borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(initials.toUpperCase(),
                    style: AppTypography.labelLarge.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            const Gap(12),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('${employee.firstName} ${employee.lastName}',
                          style: AppTypography.headlineSmall),
                      if (employee.role == 'ADMIN') ...[
                        const Gap(6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('Admin',
                              style: AppTypography.labelSmall.copyWith(color: AppColors.primary, fontSize: 9)),
                        ),
                      ],
                    ],
                  ),
                  const Gap(2),
                  Text(
                    '${employee.designation ?? 'Staff'} · ${employee.department ?? 'General'}',
                    style: AppTypography.labelSmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            // Status + Arrow
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: (employee.isActive ? AppColors.success : AppColors.error).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    employee.isActive ? 'Active' : 'Inactive',
                    style: TextStyle(
                      color: employee.isActive ? AppColors.success : AppColors.error,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Gap(4),
                Text(employee.employeeId, style: AppTypography.bodySmall.copyWith(color: AppColors.textHint)),
              ],
            ),
            const Gap(8),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textHint, size: 20),
          ],
        ),
      ),
    );
  }
}
