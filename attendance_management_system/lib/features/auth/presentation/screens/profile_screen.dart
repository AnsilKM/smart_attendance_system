import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/router/app_router.dart';
import '../providers/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  void _showEditProfile(BuildContext context, WidgetRef ref, dynamic user) {
    final firstNameController = TextEditingController(text: user.firstName);
    final lastNameController = TextEditingController(text: user.lastName);
    final phoneController = TextEditingController(text: user.phone);
    final deptController = TextEditingController(text: user.department);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacing24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Edit Profile', style: AppTypography.headlineMedium),
              const Gap(AppTheme.spacing20),
              Row(
                children: [
                  Expanded(
                      child: AppTextField(
                          label: 'First Name',
                          controller: firstNameController)),
                  const Gap(AppTheme.spacing16),
                  Expanded(
                      child: AppTextField(
                          label: 'Last Name', controller: lastNameController)),
                ],
              ),
              const Gap(AppTheme.spacing16),
              AppTextField(
                  label: 'Phone Number',
                  controller: phoneController,
                  keyboardType: TextInputType.phone),
              const Gap(AppTheme.spacing16),
              AppTextField(label: 'Department', controller: deptController),
              const Gap(AppTheme.spacing32),
              AppButton(
                label: 'Save Changes',
                onPressed: () async {
                  await ref.read(authProvider.notifier).updateProfile(
                        firstName: firstNameController.text,
                        lastName: lastNameController.text,
                        phone: phoneController.text,
                        department: deptController.text,
                      );
                  if (context.mounted) Navigator.pop(context);
                },
              ),
              const Gap(AppTheme.spacing16),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            onPressed: () => _showEditProfile(context, ref, user),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          if (ref.watch(authProvider).isLoading)
            const LinearProgressIndicator(
              backgroundColor: Colors.transparent,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              minHeight: 2,
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.read(authProvider.notifier).getProfile(),
              backgroundColor: AppColors.surface,
              color: AppColors.primary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics()),
                padding: const EdgeInsets.all(AppTheme.spacing24),
                child: Column(
                  children: [
                    // ── Avatar & Name ─────────────────────────────────────────
                    Center(
                      child: Column(
                        children: [
                          _ProfileAvatar(user: user),
                          const Gap(AppTheme.spacing16),
                          Text('${user.firstName} ${user.lastName}',
                              style: AppTypography.headlineSmall.copyWith(
                                  fontWeight: FontWeight.w900, fontSize: 24)),
                          Text(user.employeeId,
                              style: AppTypography.labelLarge.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1)),
                        ],
                      ),
                    ),

                    const Gap(AppTheme.spacing32),

                    // ── Info Grid ─────────────────────────────────────────────
                    Row(
                      children: [
                        Expanded(
                          child: _InfoCard(
                              label: 'Department',
                              value: user.department,
                              icon: Icons.business_rounded),
                        ),
                        const Gap(AppTheme.spacing16),
                        Expanded(
                          child: _InfoCard(
                              label: 'Role',
                              value: user.role,
                              icon: Icons.badge_outlined),
                        ),
                      ],
                    ),
                    const Gap(AppTheme.spacing16),

                    _DetailedInfoTile(
                        label: 'Email Address',
                        value: user.email,
                        icon: Icons.email_outlined),
                    const Gap(AppTheme.spacing12),
                    _DetailedInfoTile(
                        label: 'Phone Number',
                        value: user.phone ?? 'Not provided',
                        icon: Icons.phone_outlined),

                    const Gap(AppTheme.spacing32),

                    // ── Security & Actions ─────────────────────────────────────
                    AppButton(
                      label: 'Change Password',
                      variant: AppButtonVariant.outlined,
                      onPressed: () => context.push(AppRoutes.changePassword),
                      leadingIcon:
                          const Icon(Icons.lock_outline_rounded, size: 18),
                    ),
                    const Gap(AppTheme.spacing16),
                    AppButton(
                      label: 'Sign Out',
                      variant: AppButtonVariant.danger,
                      onPressed: () => _showLogoutDialog(context, ref),
                      leadingIcon: const Icon(Icons.logout_rounded, size: 18),
                    ),

                    const Gap(60),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(authProvider.notifier).logout();
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  final dynamic user;
  const _ProfileAvatar({required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.primaryGradient,
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2), width: 4),
        boxShadow: [
          BoxShadow(color: AppColors.primary.withValues(alpha: 0.2), blurRadius: 20, spreadRadius: 2)
        ],
      ),
      child: Center(
        child: Text(
          user.firstName[0].toUpperCase(),
          style: AppTypography.displaySmall.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _InfoCard({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacing16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const Gap(AppTheme.spacing12),
          Text(label, style: AppTypography.labelSmall.copyWith(color: AppColors.textHint, fontSize: 10)),
          const Gap(4),
          Text(value, style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _DetailedInfoTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _DetailedInfoTile({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: AppColors.primary, size: 18),
          ),
          const Gap(AppTheme.spacing16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTypography.labelSmall.copyWith(color: AppColors.textHint, fontSize: 10)),
                Text(value, style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
