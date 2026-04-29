import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../providers/auth_provider.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _oldController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _oldController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _handleUpdate() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await ref.read(authProvider.notifier).changePassword(
          currentPassword: _oldController.text,
          newPassword: _newController.text,
        );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password changed successfully. Please login again.')),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ref.read(authProvider).error ?? 'Failed to change password')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(authProvider).status;
    final isLoading = status == AuthStatus.loading;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Change Password')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacing24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Security Update', style: AppTypography.headlineMedium),
              const Gap(AppTheme.spacing8),
              Text(
                'Changing your password will log you out from all other devices.',
                style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
              ),
              const Gap(AppTheme.spacing32),
              AppTextField(
                label: 'Current Password',
                obscureText: true,
                showPasswordToggle: true,
                controller: _oldController,
                validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
              ),
              const Gap(AppTheme.spacing20),
              AppTextField(
                label: 'New Password',
                obscureText: true,
                showPasswordToggle: true,
                controller: _newController,
                validator: (v) {
                  if (v == null || v.length < 8) return 'Min 8 characters';
                  return null;
                },
              ),
              const Gap(AppTheme.spacing20),
              AppTextField(
                label: 'Confirm New Password',
                obscureText: true,
                showPasswordToggle: true,
                controller: _confirmController,
                validator: (v) => (v != _newController.text) ? 'Passwords do not match' : null,
              ),
              const Gap(AppTheme.spacing40),
              AppButton(
                label: 'Update Security',
                isLoading: isLoading,
                onPressed: _handleUpdate,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
