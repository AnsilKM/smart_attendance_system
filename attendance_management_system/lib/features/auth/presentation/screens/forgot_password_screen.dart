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
import '../providers/auth_provider.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isLoading = false;
  bool _emailSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final success = await ref
        .read(authProvider.notifier)
        .forgotPassword(_emailController.text.trim());

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      setState(() => _emailSent = true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: AppColors.error, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Something went wrong. Please try again.',
                  style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.card,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            side: const BorderSide(color: AppColors.error, width: 0.5),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spacing24),
          child: _emailSent ? _buildSuccessView() : _buildFormView(),
        ),
      ),
    );
  }

  Widget _buildFormView() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Gap(AppTheme.spacing16),

          // ── Icon ──────────────────────────────────────────────────────
          Center(
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppColors.primaryShadow,
              ),
              child: const Icon(
                Icons.lock_reset_rounded,
                size: 38,
                color: Colors.white,
              ),
            ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
          ),

          const Gap(AppTheme.spacing32),

          Text(
            'Reset Password',
            style: AppTypography.displaySmall,
          ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.3, end: 0),

          const Gap(AppTheme.spacing8),

          Text(
            'Enter the email address associated with your account and we\'ll send you a reset code.',
            style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
          ).animate(delay: 200.ms).fadeIn(),

          const Gap(AppTheme.spacing40),

          AppTextField(
            label: 'Email Address',
            hint: 'your@company.com',
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            prefixIcon: const Icon(Icons.email_outlined, size: 18),
            onSubmitted: (_) => _handleSubmit(),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Email is required';
              if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v.trim())) {
                return 'Enter a valid email address';
              }
              return null;
            },
          ).animate(delay: 300.ms).fadeIn().slideX(begin: -0.1, end: 0),

          const Gap(AppTheme.spacing32),

          AppButton(
            label: 'Send Reset Code',
            onPressed: _isLoading ? null : _handleSubmit,
            isLoading: _isLoading,
            leadingIcon: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
          ).animate(delay: 400.ms).fadeIn().slideY(begin: 0.3, end: 0),

          const Gap(AppTheme.spacing24),

          Center(
            child: TextButton(
              onPressed: () => context.pop(),
              child: Text(
                'Back to Sign In',
                style: AppTypography.labelMedium.copyWith(color: AppColors.textSecondary),
              ),
            ),
          ).animate(delay: 500.ms).fadeIn(),
        ],
      ),
    );
  }

  Widget _buildSuccessView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Gap(AppTheme.spacing40),
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            color: AppColors.success.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.mark_email_read_rounded, size: 52, color: AppColors.success),
        ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),

        const Gap(AppTheme.spacing32),

        Text('Check Your Email', style: AppTypography.displaySmall, textAlign: TextAlign.center)
            .animate(delay: 100.ms).fadeIn().slideY(begin: 0.3, end: 0),

        const Gap(AppTheme.spacing12),

        Text(
          'A password reset code has been sent to\n${_emailController.text.trim()}',
          style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
          textAlign: TextAlign.center,
        ).animate(delay: 200.ms).fadeIn(),

        const Gap(AppTheme.spacing16),

        Container(
          padding: const EdgeInsets.all(AppTheme.spacing16),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline, color: AppColors.primary, size: 16),
              const Gap(AppTheme.spacing8),
              Expanded(
                child: Text(
                  'During development, your reset code appears in the backend server logs.',
                  style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
        ).animate(delay: 300.ms).fadeIn(),

        const Gap(AppTheme.spacing40),

        AppButton(
          label: 'Back to Sign In',
          onPressed: () => context.go('/login'),
          leadingIcon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 18),
        ).animate(delay: 400.ms).fadeIn().slideY(begin: 0.3, end: 0),
      ],
    );
  }
}
