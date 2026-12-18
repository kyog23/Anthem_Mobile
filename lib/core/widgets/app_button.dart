import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../constants/app_text_styles.dart';
import '../theme/app_palette.dart';
import 'pressable_scale.dart';

enum AppButtonVariant { primary, outline, ghost, danger }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.expand = true,
    this.height = AppSizes.buttonHeight,
  });

  const AppButton.outline({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.expand = true,
    this.height = AppSizes.buttonHeight,
  }) : variant = AppButtonVariant.outline;

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool isLoading;
  final bool expand;
  final double height;

  bool get _enabled => onPressed != null && !isLoading;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    final Color fg = switch (variant) {
      AppButtonVariant.primary || AppButtonVariant.danger => AppColors.white,
      AppButtonVariant.outline || AppButtonVariant.ghost => p.textPrimary,
    };

    final BoxDecoration decoration = switch (variant) {
      AppButtonVariant.primary => BoxDecoration(
          gradient: _enabled ? AppColors.primaryGradient : null,
          color: _enabled ? null : p.surfaceAlt,
          borderRadius: const BorderRadius.all(Radius.circular(14)),
          border: _enabled
              ? Border.all(color: AppColors.white.withValues(alpha: 0.16))
              : Border.all(color: p.border),
          boxShadow: _enabled
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.34),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
      AppButtonVariant.outline => BoxDecoration(
          color: p.surface,
          borderRadius: const BorderRadius.all(Radius.circular(14)),
          border: Border.all(color: p.border, width: 1.2),
        ),
      AppButtonVariant.ghost => const BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
      AppButtonVariant.danger => const BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
    };

    final content = isLoading
        ? SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.4, color: fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, color: fg, size: 20), Gap.w8],
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelLarge.copyWith(
                    color: _enabled || variant != AppButtonVariant.primary ? fg : p.textMuted,
                  ),
                ),
              ),
              if (trailingIcon != null) ...[Gap.w8, Icon(trailingIcon, color: fg, size: 20)],
            ],
          );

    return PressableScale(
      onTap: _enabled ? onPressed : null,
      child: AnimatedContainer(
        duration: AppSizes.normal,
        height: height,
        width: expand ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.s24),
        decoration: decoration,
        alignment: Alignment.center,
        child: content,
      ),
    );
  }
}

/// Tombol ikon bulat (back, notifikasi, share, dll).
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.badge = false,
    this.size = 44,
    this.glass = false,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final bool badge;
  final double size;
  final bool glass;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return PressableScale(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: glass ? AppColors.black.withValues(alpha: 0.35) : p.surface,
          shape: BoxShape.circle,
          border: Border.all(
            color: glass ? AppColors.white.withValues(alpha: 0.15) : p.border,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, size: AppSizes.iconMd, color: glass ? AppColors.white : p.textPrimary),
            if (badge)
              Positioned(
                top: size * 0.24,
                right: size * 0.26,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    shape: BoxShape.circle,
                    border: Border.all(color: p.surface, width: 1.5),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
