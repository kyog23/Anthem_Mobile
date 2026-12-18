import 'dart:ui';

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../theme/app_palette.dart';

/// Background dengan "blob" neon blur — memberi nuansa panggung konser.
class GradientBackground extends StatelessWidget {
  const GradientBackground({super.key, required this.child, this.intensity = 1});

  final Widget child;
  final double intensity;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final alpha = (context.isDark ? 0.45 : 0.25) * intensity;
    return Stack(
      children: [
        Positioned.fill(child: ColoredBox(color: p.background)),
        Positioned(
          top: -120,
          left: -80,
          child: _Blob(color: AppColors.primary.withValues(alpha: alpha), size: 320),
        ),
        Positioned(
          top: 120,
          right: -120,
          child: _Blob(color: AppColors.secondary.withValues(alpha: alpha * 0.8), size: 280),
        ),
        Positioned(
          bottom: -140,
          left: 40,
          child: _Blob(color: AppColors.accent.withValues(alpha: alpha * 0.45), size: 300),
        ),
        Positioned.fill(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
            child: const ColoredBox(color: AppColors.transparent),
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}
