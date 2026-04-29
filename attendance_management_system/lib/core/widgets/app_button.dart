import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';

/// Variant enum for button styles
enum AppButtonVariant { primary, secondary, outlined, ghost, danger }

/// Production-grade reusable button with gradient, loading, and icon support
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final bool isFullWidth;
  final Widget? leadingIcon;
  final Widget? trailingIcon;
  final double? height;
  final double? borderRadius;
  final EdgeInsetsGeometry? padding;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.isFullWidth = true,
    this.leadingIcon,
    this.trailingIcon,
    this.height,
    this.borderRadius,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null || isLoading;
    final radius = BorderRadius.circular(borderRadius ?? AppTheme.radiusMedium);

    return SizedBox(
      width: isFullWidth ? double.infinity : null,
      height: height ?? 52,
      child: _buildButton(isDisabled, radius),
    );
  }

  Widget _buildButton(bool isDisabled, BorderRadius radius) {
    switch (variant) {
      case AppButtonVariant.primary:
        return _GradientButton(
          label: label,
          onPressed: isDisabled ? null : onPressed,
          isLoading: isLoading,
          leadingIcon: leadingIcon,
          trailingIcon: trailingIcon,
          radius: radius,
          padding: padding,
        );

      case AppButtonVariant.secondary:
        return ElevatedButton(
          onPressed: isDisabled ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.secondary,
            shape: RoundedRectangleBorder(borderRadius: radius),
            padding: padding,
          ),
          child: _ButtonContent(
            label: label,
            isLoading: isLoading,
            leadingIcon: leadingIcon,
            trailingIcon: trailingIcon,
          ),
        );

      case AppButtonVariant.outlined:
        return OutlinedButton(
          onPressed: isDisabled ? null : onPressed,
          style: OutlinedButton.styleFrom(
            side: BorderSide(
              color: isDisabled ? AppColors.border : AppColors.primary,
              width: 1.5,
            ),
            shape: RoundedRectangleBorder(borderRadius: radius),
            padding: padding,
          ),
          child: _ButtonContent(
            label: label,
            isLoading: isLoading,
            leadingIcon: leadingIcon,
            trailingIcon: trailingIcon,
            labelColor: isDisabled ? AppColors.textDisabled : AppColors.primary,
          ),
        );

      case AppButtonVariant.ghost:
        return TextButton(
          onPressed: isDisabled ? null : onPressed,
          style: TextButton.styleFrom(
            shape: RoundedRectangleBorder(borderRadius: radius),
            padding: padding,
          ),
          child: _ButtonContent(
            label: label,
            isLoading: isLoading,
            leadingIcon: leadingIcon,
            trailingIcon: trailingIcon,
            labelColor: AppColors.textSecondary,
          ),
        );

      case AppButtonVariant.danger:
        return ElevatedButton(
          onPressed: isDisabled ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.error,
            shape: RoundedRectangleBorder(borderRadius: radius),
            padding: padding,
          ),
          child: _ButtonContent(
            label: label,
            isLoading: isLoading,
            leadingIcon: leadingIcon,
            trailingIcon: trailingIcon,
          ),
        );
    }
  }
}

// ── Gradient Primary Button ────────────────────────────────────────────────

class _GradientButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Widget? leadingIcon;
  final Widget? trailingIcon;
  final BorderRadius radius;
  final EdgeInsetsGeometry? padding;

  const _GradientButton({
    required this.label,
    this.onPressed,
    required this.isLoading,
    this.leadingIcon,
    this.trailingIcon,
    required this.radius,
    this.padding,
  });

  @override
  State<_GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<_GradientButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDisabled = widget.onPressed == null;

    return GestureDetector(
      onTapDown: isDisabled ? null : (_) {
        _controller.forward();
      },
      onTapUp: isDisabled ? null : (_) {
        _controller.reverse();
        widget.onPressed?.call();
      },
      onTapCancel: isDisabled ? null : () {
        _controller.reverse();
      },
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) => Transform.scale(
          scale: _scaleAnimation.value,
          child: child,
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            gradient: isDisabled
                ? null
                : AppColors.primaryGradient,
            color: isDisabled ? AppColors.border : null,
            borderRadius: widget.radius,
            boxShadow: isDisabled ? [] : AppColors.primaryShadow,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: null, // Handled by GestureDetector
              borderRadius: widget.radius,
              child: Padding(
                padding: widget.padding ??
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                child: _ButtonContent(
                  label: widget.label,
                  isLoading: widget.isLoading,
                  leadingIcon: widget.leadingIcon,
                  trailingIcon: widget.trailingIcon,
                  labelColor: isDisabled ? AppColors.textDisabled : Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Button Content ─────────────────────────────────────────────────────────

class _ButtonContent extends StatelessWidget {
  final String label;
  final bool isLoading;
  final Widget? leadingIcon;
  final Widget? trailingIcon;
  final Color? labelColor;

  const _ButtonContent({
    required this.label,
    required this.isLoading,
    this.leadingIcon,
    this.trailingIcon,
    this.labelColor,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          valueColor: AlwaysStoppedAnimation<Color>(
            labelColor ?? Colors.white,
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (leadingIcon != null) ...[
          leadingIcon!,
          const SizedBox(width: 8),
        ],
        Text(
          label,
          style: AppTypography.buttonText.copyWith(color: labelColor),
        ),
        if (trailingIcon != null) ...[
          const SizedBox(width: 8),
          trailingIcon!,
        ],
      ],
    );
  }
}
