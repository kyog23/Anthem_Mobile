import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/validators.dart';

class PasswordStrengthIndicator extends StatelessWidget {
  const PasswordStrengthIndicator({super.key, required this.password});

  final String password;

  static const _labels = ['Sangat lemah', 'Lemah', 'Cukup', 'Kuat', 'Sangat kuat'];
  static const _colors = [
    AppColors.error,
    AppColors.error,
    AppColors.warning,
    AppColors.success,
    AppColors.accent,
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final score = Validators.passwordStrength(password);
    return AnimatedSize(
      duration: AppSizes.normal,
      child: password.isEmpty
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(top: AppSizes.s12),
              child: Row(
                children: [
                  for (var i = 0; i < 4; i++) ...[
                    Expanded(
                      child: AnimatedContainer(
                        duration: AppSizes.normal,
                        height: 5,
                        decoration: BoxDecoration(
                          color: i < score ? _colors[score] : p.border,
                          borderRadius: AppSizes.radiusFull,
                        ),
                      ),
                    ),
                    if (i < 3) Gap.w4,
                  ],
                  Gap.w12,
                  Text(
                    _labels[score],
                    style: AppTextStyles.labelSmall.copyWith(color: _colors[score]),
                  ),
                ],
              ),
            ),
    );
  }
}
