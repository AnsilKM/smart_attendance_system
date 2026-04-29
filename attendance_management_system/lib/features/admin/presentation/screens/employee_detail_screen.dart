import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../providers/admin_provider.dart';
import '../../../auth/domain/entities/user_entity.dart';

class EmployeeDetailScreen extends ConsumerStatefulWidget {
  final String employeeId;
  const EmployeeDetailScreen({super.key, required this.employeeId});

  @override
  ConsumerState<EmployeeDetailScreen> createState() => _EmployeeDetailScreenState();
}

class _EmployeeDetailScreenState extends ConsumerState<EmployeeDetailScreen> {
  UserEntity? _employee;
  bool _isEditing = false;
  bool _isSaving = false;

  // Edit controllers
  late TextEditingController _firstNameCtrl;
  late TextEditingController _lastNameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _deptCtrl;
  late TextEditingController _designationCtrl;
  late TextEditingController _companyCtrl;

  @override
  void initState() {
    super.initState();
    _firstNameCtrl = TextEditingController();
    _lastNameCtrl = TextEditingController();
    _phoneCtrl = TextEditingController();
    _deptCtrl = TextEditingController();
    _designationCtrl = TextEditingController();
    _companyCtrl = TextEditingController();

    // Find employee from provider state
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadEmployee();
    });
  }

  void _loadEmployee() {
    final employees = ref.read(adminProvider).employees;
    final emp = employees.where((e) => e.id == widget.employeeId).firstOrNull;
    if (emp != null) {
      setState(() {
        _employee = emp;
        _populateControllers(emp);
      });
    }
  }

  void _populateControllers(UserEntity emp) {
    _firstNameCtrl.text = emp.firstName;
    _lastNameCtrl.text = emp.lastName;
    _phoneCtrl.text = emp.phone ?? '';
    _deptCtrl.text = emp.department ?? '';
    _designationCtrl.text = emp.designation ?? '';
    _companyCtrl.text = emp.companyName ?? '';
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _phoneCtrl.dispose();
    _deptCtrl.dispose();
    _designationCtrl.dispose();
    _companyCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    setState(() => _isSaving = true);
    final success = await ref.read(adminProvider.notifier).updateEmployee(
      widget.employeeId,
      {
        'firstName': _firstNameCtrl.text.trim(),
        'lastName': _lastNameCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'department': _deptCtrl.text.trim(),
        'designation': _designationCtrl.text.trim(),
        'companyName': _companyCtrl.text.trim(),
      },
    );
    setState(() {
      _isSaving = false;
      if (success) {
        _loadEmployee();
        _isEditing = false;
      }
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Employee updated!' : 'Update failed'),
          backgroundColor: success ? AppColors.success : AppColors.error,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  Future<void> _toggleStatus() async {
    if (_employee == null) return;
    final newStatus = !_employee!.isActive;
    final msg = newStatus ? 'activate' : 'deactivate';
    final confirmed = await _showConfirmDialog(
      'Confirm $msg',
      'Are you sure you want to $msg ${_employee!.firstName}?',
      confirmLabel: newStatus ? 'Activate' : 'Deactivate',
      destructive: !newStatus,
    );
    if (confirmed == true) {
      await ref.read(adminProvider.notifier).updateEmployeeStatus(widget.employeeId, newStatus);
      _loadEmployee();
    }
  }

  Future<void> _changeRole() async {
    if (_employee == null) return;
    final newRole = _employee!.role == 'ADMIN' ? 'EMPLOYEE' : 'ADMIN';
    final confirmed = await _showConfirmDialog(
      'Change Role',
      'Promote ${_employee!.firstName} to ${newRole == 'ADMIN' ? 'Admin' : 'Employee'}?',
      confirmLabel: 'Confirm',
      destructive: false,
    );
    if (confirmed == true) {
      await ref.read(adminProvider.notifier).updateEmployeeRole(widget.employeeId, newRole);
      _loadEmployee();
    }
  }

  Future<void> _deleteEmployee() async {
    final confirmed = await _showConfirmDialog(
      'Delete Employee',
      'This will permanently delete ${_employee?.firstName ?? 'this employee'} and all their data. This cannot be undone.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (confirmed == true) {
      final success = await ref.read(adminProvider.notifier).deleteEmployee(widget.employeeId);
      if (success && mounted) context.pop();
    }
  }

  Future<bool?> _showConfirmDialog(String title, String message,
      {required String confirmLabel, required bool destructive}) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusXLarge)),
        title: Text(title, style: AppTypography.headlineMedium),
        content: Text(message, style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: AppTypography.labelMedium.copyWith(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: destructive ? AppColors.error : AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusMedium)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Keep employee in sync when provider updates
    ref.listen(adminProvider, (_, next) {
      final emp = next.employees.where((e) => e.id == widget.employeeId).firstOrNull;
      if (emp != null && mounted) {
        setState(() {
          _employee = emp;
          if (!_isEditing) _populateControllers(emp);
        });
      }
    });

    final emp = _employee;
    if (emp == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(backgroundColor: Colors.transparent),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final initials = '${emp.firstName[0]}${emp.lastName.isNotEmpty ? emp.lastName[0] : ''}';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text(_isEditing ? 'Edit Employee' : 'Employee Detail', style: AppTypography.headlineMedium),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit_rounded),
              onPressed: () => setState(() => _isEditing = true),
            )
          else
            TextButton(
              onPressed: () {
                setState(() { _isEditing = false; _populateControllers(emp); });
              },
              child: Text('Cancel', style: AppTypography.labelMedium.copyWith(color: AppColors.textSecondary)),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacing20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Profile Hero ─────────────────────────────────────────
            Center(
              child: Column(
                children: [
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      shape: BoxShape.circle,
                      boxShadow: AppColors.primaryShadow,
                    ),
                    child: Center(
                      child: Text(
                        initials.toUpperCase(),
                        style: AppTypography.displaySmall.copyWith(color: Colors.white),
                      ),
                    ),
                  ).animate().scale(curve: Curves.elasticOut, duration: 500.ms),
                  const Gap(12),
                  Text('${emp.firstName} ${emp.lastName}', style: AppTypography.headlineLarge)
                      .animate(delay: 100.ms).fadeIn(),
                  Text(emp.employeeId, style: AppTypography.bodySmall.copyWith(color: AppColors.textHint))
                      .animate(delay: 150.ms).fadeIn(),
                  const Gap(8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _StatusChip(label: emp.isActive ? 'Active' : 'Inactive', active: emp.isActive),
                      const Gap(8),
                      _StatusChip(label: emp.role == 'ADMIN' ? 'Admin' : 'Employee', isRole: true),
                    ],
                  ),
                ],
              ),
            ),

            const Gap(AppTheme.spacing32),

            if (!_isEditing) ...[
              // ── Info Cards ────────────────────────────────────────
              _InfoCard(icon: Icons.business_rounded, label: 'Company', value: emp.companyName ?? '—'),
              const Gap(12),
              _InfoCard(icon: Icons.apartment_rounded, label: 'Department', value: emp.department ?? '—'),
              const Gap(12),
              _InfoCard(icon: Icons.badge_rounded, label: 'Designation', value: emp.designation ?? '—'),
              const Gap(12),
              _InfoCard(icon: Icons.email_outlined, label: 'Email', value: emp.email),
              const Gap(12),
              _InfoCard(icon: Icons.phone_outlined, label: 'Phone', value: emp.phone ?? '—'),
              const Gap(12),
              _InfoCard(
                icon: Icons.calendar_today_rounded,
                label: 'Joined',
                value: '${emp.joiningDate.day}/${emp.joiningDate.month}/${emp.joiningDate.year}',
              ),

              const Gap(AppTheme.spacing32),

              // ── Actions ───────────────────────────────────────────
              Text('Actions', style: AppTypography.headlineSmall),
              const Gap(16),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: emp.isActive ? 'Deactivate' : 'Activate',
                      variant: AppButtonVariant.secondary,
                      onPressed: _toggleStatus,
                      leadingIcon: Icon(
                        emp.isActive ? Icons.person_off_rounded : Icons.person_add_rounded,
                        color: emp.isActive ? AppColors.error : AppColors.success,
                        size: 18,
                      ),
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    child: AppButton(
                      label: emp.role == 'ADMIN' ? 'Demote' : 'Make Admin',
                      variant: AppButtonVariant.secondary,
                      onPressed: _changeRole,
                      leadingIcon: Icon(
                        emp.role == 'ADMIN' ? Icons.shield_outlined : Icons.verified_user_rounded,
                        color: AppColors.primary,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),

              const Gap(16),

              AppButton(
                label: 'Delete Employee',
                variant: AppButtonVariant.secondary,
                onPressed: _deleteEmployee,
                leadingIcon: const Icon(Icons.delete_forever_rounded, color: AppColors.error, size: 18),
              ),
            ] else ...[
              // ── Edit Form ─────────────────────────────────────────
              Text('Edit Details', style: AppTypography.headlineSmall),
              const Gap(16),
              Row(
                children: [
                  Expanded(child: AppTextField(label: 'First Name', controller: _firstNameCtrl, textCapitalization: TextCapitalization.sentences)),
                  const Gap(12),
                  Expanded(child: AppTextField(label: 'Last Name', controller: _lastNameCtrl, textCapitalization: TextCapitalization.sentences)),
                ],
              ),
              const Gap(14),
              AppTextField(label: 'Phone', controller: _phoneCtrl, keyboardType: TextInputType.phone),
              const Gap(14),
              AppTextField(label: 'Company', controller: _companyCtrl, textCapitalization: TextCapitalization.sentences),
              const Gap(14),
              AppTextField(label: 'Department', controller: _deptCtrl, textCapitalization: TextCapitalization.sentences),
              const Gap(14),
              AppTextField(label: 'Designation', controller: _designationCtrl, textCapitalization: TextCapitalization.sentences),
              const Gap(28),
              AppButton(
                label: 'Save Changes',
                onPressed: _isSaving ? null : _saveChanges,
                isLoading: _isSaving,
                leadingIcon: const Icon(Icons.save_rounded, color: Colors.white, size: 18),
              ),
            ],

            const Gap(80),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final bool? active;
  final bool isRole;
  const _StatusChip({required this.label, this.active, this.isRole = false});

  @override
  Widget build(BuildContext context) {
    final color = isRole ? AppColors.primary : (active == true ? AppColors.success : AppColors.error);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(label, style: AppTypography.labelSmall.copyWith(color: color)),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoCard({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTypography.labelSmall.copyWith(color: AppColors.textHint)),
                Text(value, style: AppTypography.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
