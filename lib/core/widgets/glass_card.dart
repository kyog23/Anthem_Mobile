import 'dart:ui';

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../theme/app_palette.dart';

/// Card dengan efek kaca (glassmorphism).
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSizes.s16),
    this.borderRadius = AppSizes.radius20,
    this.blur = 18,
    this.onDark = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;
  final double blur;

  /// `true` bila diletakkan di atas gambar (selalu gelap transparan).
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: onDark ? AppColors.white.withValues(alpha: 0.12) : p.glass,
            borderRadius: borderRadius,
            border: Border.all(
              color: onDark ? AppColors.white.withValues(alpha: 0.18) : p.border.withValues(alpha: 0.6),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Card solid standar.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSizes.s16),
    this.borderRadius = AppSizes.radius20,
    this.highlighted = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AnimatedContainer(
      duration: AppSizes.normal,
      padding: padding,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: borderRadius,
        border: Border.all(
          color: highlighted ? AppColors.primary : p.border,
          width: highlighted ? 1.6 : 1,
        ),
        boxShadow: highlighted
            ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.25), blurRadius: 20)]
            : null,
      ),
      child: child,
    );
  }
}
