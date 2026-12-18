import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../constants/app_text_styles.dart';

enum SnackType { success, error, info }

/// Snackbar seragam di seluruh aplikasi.
void showAppSnackBar(BuildContext context, String message, {SnackType type = SnackType.info}) {
  final (Color color, IconData icon) = switch (type) {
    SnackType.success => (AppColors.success, Icons.check_circle_rounded),
    SnackType.error => (AppColors.error, Icons.error_rounded),
    SnackType.info => (AppColors.accent, Icons.info_rounded),
  };
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        margin: const EdgeInsets.all(AppSizes.s16),
        content: Row(
          children: [
            Icon(icon, color: color),
            Gap.w12,
            Expanded(child: Text(message, style: AppTextStyles.bodyMedium)),
          ],
        ),
      ),
    );
}
