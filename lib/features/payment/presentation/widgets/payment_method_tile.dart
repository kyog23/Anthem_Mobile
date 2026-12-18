import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../data/models/payment_method_model.dart';

class PaymentMethodTile extends StatelessWidget {
  const PaymentMethodTile({
    super.key,
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final PaymentMethodModel method;
  final bool selected;
  final VoidCallback onTap;

  Color _parseColor(String? hex) {
    if (hex == null || hex.length != 6) return AppColors.primary;
    return Color(int.parse('FF$hex', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final brand = _parseColor(method.brandColor);
    final shortTag = method.name.split(' ').first.toUpperCase();

    return PressableScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppSizes.fast,
        padding: const EdgeInsets.all(AppSizes.s12),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary.withValues(alpha: 0.1) : p.surface,
          borderRadius: AppSizes.radius16,
          border: Border.all(
            color: selected ? AppColors.primary : p.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: brand.withValues(alpha: 0.16),
                borderRadius: AppSizes.radius12,
                border: Border.all(color: brand.withValues(alpha: 0.4)),
              ),
              child: Text(
                shortTag.length > 5 ? shortTag.substring(0, 5) : shortTag,
                style: AppTextStyles.labelSmall.copyWith(
                  color: brand,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Gap.w12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    method.name,
                    style: AppTextStyles.titleSmall.copyWith(color: p.textPrimary),
                  ),
                  Text(
                    'Biaya admin ${CurrencyFormatter.rupiah(method.fee)}',
                    style: AppTextStyles.bodySmall.copyWith(color: p.textMuted),
                  ),
                ],
              ),
            ),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: selected ? AppColors.primaryGradient : null,
                border: Border.all(
                  color: selected ? AppColors.transparent : p.textMuted,
                  width: 1.5,
                ),
              ),
              child: selected
                  ? const Icon(Icons.check_rounded, size: 14, color: AppColors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
