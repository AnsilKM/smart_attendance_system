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

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _departmentController = TextEditingController();
  final _companyController = TextEditingController();
  final _designationController = TextEditingController();

  int _currentStep = 0;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneController.dispose();
    _departmentController.dispose();
    _companyController.dispose();
    _designationController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await ref.read(authProvider.notifier).register(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          phone: _phoneController.text.trim(),
          companyName: _companyController.text.trim(),
          department: _departmentController.text.trim(),
          designation: _designationController.text.trim(),
        );

    if (!success && mounted) {
      final error = ref.read(authProvider).error;
      _showError(error ?? 'Registration failed. Please try again.');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: AppColors.error, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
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

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text('Create Account', style: AppTypography.headlineSmall),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spacing24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header ────────────────────────────────────────────
                Text(
                  'Join SmartTrack',
                  style: AppTypography.displaySmall,
                ).animate().fadeIn(duration: 400.ms),

                const Gap(AppTheme.spacing8),

                Text(
                  'Create your employee account to get started',
                  style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
                ).animate(delay: 100.ms).fadeIn(),

                const Gap(AppTheme.spacing32),

                // ── Progress Indicator ─────────────────────────────────
                _buildProgressBar(),

                const Gap(AppTheme.spacing32),

                // ── Step 1: Personal Info ──────────────────────────────
                if (_currentStep == 0) ..._buildStep1(),

                // ── Step 2: Account Details ────────────────────────────
                if (_currentStep == 1) ..._buildStep2(),

                // ── Step 3: Work Details ───────────────────────────────
                if (_currentStep == 2) ..._buildStep3(isLoading),

                const Gap(AppTheme.spacing24),

                // ── Back to login ──────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Already have an account?',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.pop(),
                      style: TextButton.styleFrom(
                        minimumSize: Size.zero,
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                      ),
                      child: Text(
                        'Sign In',
                        style: AppTypography.labelLarge.copyWith(color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    final steps = ['Personal', 'Account', 'Work'];
    return Row(
      children: List.generate(steps.length, (index) {
        final isActive = index <= _currentStep;
        final isCurrent = index == _currentStep;
        return Expanded(
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  gradient: isActive ? AppColors.primaryGradient : null,
                  color: isActive ? null : AppColors.surfaceVariant,
                  shape: BoxShape.circle,
                  boxShadow: isCurrent ? AppColors.primaryShadow : [],
                ),
                child: Center(
                  child: isActive && !isCurrent
                      ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
                      : Text(
                          '${index + 1}',
                          style: AppTypography.labelSmall.copyWith(
                            color: isActive ? Colors.white : AppColors.textHint,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
              if (index < steps.length - 1)
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: 2,
                    color: index < _currentStep ? AppColors.primary : AppColors.border,
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  List<Widget> _buildStep1() {
    return [
      Row(
        children: [
          Expanded(
            child: AppTextField(
              label: 'First Name',
              hint: 'John',
              controller: _firstNameController,
              prefixIcon: const Icon(Icons.person_outline, size: 18),
              validator: (v) => (v == null || v.trim().length < 2) ? 'Min 2 characters' : null,
              textInputAction: TextInputAction.next,
            ),
          ),
          const Gap(AppTheme.spacing16),
          Expanded(
            child: AppTextField(
              label: 'Last Name',
              hint: 'Doe',
              controller: _lastNameController,
              prefixIcon: const Icon(Icons.person_outline, size: 18),
              validator: (v) => (v == null || v.trim().length < 2) ? 'Min 2 characters' : null,
              textInputAction: TextInputAction.next,
            ),
          ),
        ],
      ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.1, end: 0),

      const Gap(AppTheme.spacing20),

      AppTextField(
        label: 'Phone Number',
        hint: '+91 91234 56789',
        controller: _phoneController,
        keyboardType: TextInputType.phone,
        prefixIcon: const Icon(Icons.phone_outlined, size: 18),
        validator: (v) => (v == null || v.trim().length < 10) ? 'Enter a valid phone number' : null,
        textInputAction: TextInputAction.next,
      ).animate(delay: 100.ms).fadeIn().slideX(begin: 0.1, end: 0),

      const Gap(AppTheme.spacing20),

      AppTextField(
        label: 'Company Name',
        hint: 'e.g. Acme Corp',
        controller: _companyController,
        prefixIcon: const Icon(Icons.apartment_outlined, size: 18),
        validator: (v) => (v == null || v.trim().isEmpty) ? 'Company Name is required' : null,
        textInputAction: TextInputAction.next,
      ).animate(delay: 150.ms).fadeIn().slideX(begin: 0.1, end: 0),

      const Gap(AppTheme.spacing32),

      AppButton(
        label: 'Continue',
        onPressed: () {
          if (_firstNameController.text.trim().length >= 2 &&
              _lastNameController.text.trim().length >= 2 &&
              _phoneController.text.trim().length >= 10 &&
              _companyController.text.trim().isNotEmpty) {
            setState(() => _currentStep = 1);
          } else {
            _formKey.currentState?.validate();
          }
        },
        trailingIcon: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
      ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.3, end: 0),
    ];
  }

  List<Widget> _buildStep2() {
    return [
      AppTextField(
        label: 'Email Address',
        hint: 'your@company.com',
        controller: _emailController,
        keyboardType: TextInputType.emailAddress,
        prefixIcon: const Icon(Icons.email_outlined, size: 18),
        validator: (v) {
          if (v == null || v.trim().isEmpty) return 'Email is required';
          if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v.trim())) return 'Enter a valid email';
          return null;
        },
        textInputAction: TextInputAction.next,
      ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.1, end: 0),

      const Gap(AppTheme.spacing20),

      AppTextField(
        label: 'Password',
        hint: 'Min 8 chars, 1 uppercase, 1 number, 1 symbol',
        controller: _passwordController,
        obscureText: true,
        showPasswordToggle: true,
        prefixIcon: const Icon(Icons.lock_outline, size: 18),
        validator: (v) {
          if (v == null || v.isEmpty) return 'Password is required';
          if (v.length < 8) return 'At least 8 characters';
          if (!RegExp(r'[A-Z]').hasMatch(v)) return 'Need one uppercase letter';
          if (!RegExp(r'[0-9]').hasMatch(v)) return 'Need one number';
          if (!RegExp(r'[^A-Za-z0-9]').hasMatch(v)) return 'Need one special character';
          return null;
        },
        textInputAction: TextInputAction.next,
      ).animate(delay: 100.ms).fadeIn().slideX(begin: 0.1, end: 0),

      const Gap(AppTheme.spacing20),

      AppTextField(
        label: 'Confirm Password',
        hint: 'Re-enter your password',
        controller: _confirmPasswordController,
        obscureText: true,
        showPasswordToggle: true,
        prefixIcon: const Icon(Icons.lock_outline, size: 18),
        validator: (v) {
          if (v != _passwordController.text) return 'Passwords do not match';
          return null;
        },
        textInputAction: TextInputAction.done,
      ).animate(delay: 200.ms).fadeIn().slideX(begin: 0.1, end: 0),

      const Gap(AppTheme.spacing32),

      Row(
        children: [
          Expanded(
            child: AppButton(
              label: 'Back',
              variant: AppButtonVariant.outlined,
              onPressed: () => setState(() => _currentStep = 0),
              leadingIcon: const Icon(Icons.arrow_back_rounded, size: 18),
            ),
          ),
          const Gap(AppTheme.spacing16),
          Expanded(
            child: AppButton(
              label: 'Continue',
              onPressed: () {
                if (_formKey.currentState?.validate() == true) {
                  setState(() => _currentStep = 2);
                }
              },
              trailingIcon: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
            ),
          ),
        ],
      ).animate(delay: 300.ms).fadeIn().slideY(begin: 0.3, end: 0),
    ];
  }

  List<Widget> _buildStep3(bool isLoading) {
    return [
      AppTextField(
        label: 'Department',
        hint: 'e.g. Engineering, Marketing',
        controller: _departmentController,
        prefixIcon: const Icon(Icons.business_outlined, size: 18),
        validator: (v) => (v == null || v.trim().isEmpty) ? 'Department is required' : null,
        textInputAction: TextInputAction.next,
      ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.1, end: 0),

      const Gap(AppTheme.spacing20),

      AppTextField(
        label: 'Designation',
        hint: 'e.g. Software Engineer',
        controller: _designationController,
        prefixIcon: const Icon(Icons.badge_outlined, size: 18),
        validator: (v) => (v == null || v.trim().isEmpty) ? 'Designation is required' : null,
        textInputAction: TextInputAction.done,
      ).animate(delay: 100.ms).fadeIn().slideX(begin: 0.1, end: 0),

      const Gap(AppTheme.spacing24),

      // ── Terms ──────────────────────────────────────────────────────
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
                'Your face will need to be registered after account creation for attendance verification.',
                style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
      ).animate(delay: 100.ms).fadeIn(),

      const Gap(AppTheme.spacing32),

      Row(
        children: [
          Expanded(
            child: AppButton(
              label: 'Back',
              variant: AppButtonVariant.outlined,
              onPressed: () => setState(() => _currentStep = 1),
              leadingIcon: const Icon(Icons.arrow_back_rounded, size: 18),
            ),
          ),
          const Gap(AppTheme.spacing16),
          Expanded(
            child: AppButton(
              label: 'Create Account',
              onPressed: isLoading ? null : _handleRegister,
              isLoading: isLoading,
            ),
          ),
        ],
      ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.3, end: 0),
    ];
  }
}
