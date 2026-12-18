import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/theme/app_palette.dart';
import '../../data/models/ticket_category_model.dart';

/// Visual denah venue (seat map) bergaya panggung konser.
class SeatMapCard extends StatelessWidget {
  const SeatMapCard({super.key, required this.categories});

  final List<TicketCategoryModel> categories;

  static const _zoneColors = [
    AppColors.secondary,
    AppColors.primary,
    AppColors.accent,
    AppColors.warning,
    AppColors.success,
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(AppSizes.s16),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: AppSizes.radius20,
        border: Border.all(color: p.border),
      ),
      child: Column(
        children: [
          // Panggung utama
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: AppSizes.s12),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppSizes.r12),
                bottom: Radius.circular(AppSizes.r24),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.4),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              'M A I N   S T A G E',
              style: AppTextStyles.labelMedium.copyWith(
                color: AppColors.white,
                letterSpacing: 3,
              ),
            ),
          ),
          Gap.h12,
          // VVIP / VIP dekat panggung
          _ZoneBox(
            label: 'VVIP • BARIS TERDEPAN',
            color: AppColors.secondary,
            height: 36,
            widthFactor: 0.65,
          ),
          Gap.h8,
          _ZoneBox(
            label: 'VIP • FAST LANE',
            color: AppColors.primary,
            height: 38,
            widthFactor: 0.8,
          ),
          Gap.h8,
          _ZoneBox(
            label: 'FESTIVAL • STANDING AREA',
            color: AppColors.accent,
            height: 52,
            widthFactor: 0.92,
          ),
          Gap.h8,
          Row(
            children: [
              Expanded(
                child: _ZoneBox(label: 'CAT 3 (L)', color: AppColors.success, height: 42),
              ),
              Gap.w8,
              Expanded(
                flex: 2,
                child: _ZoneBox(label: 'CAT 1 • TRIBUN TENGAH', color: AppColors.warning, height: 42),
              ),
              Gap.w8,
              Expanded(
                child: _ZoneBox(label: 'CAT 3 (R)', color: AppColors.success, height: 42),
              ),
            ],
          ),
          Gap.h16,
          // Legenda kategori
          Wrap(
            spacing: AppSizes.s12,
            runSpacing: AppSizes.s8,
            alignment: WrapAlignment.center,
            children: [
              for (var i = 0; i < categories.length; i++)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: _zoneColors[i % _zoneColors.length],
                        shape: BoxShape.circle,
                      ),
                    ),
                    Gap.w4,
                    Text(
                      categories[i].name,
                      style: AppTextStyles.labelSmall.copyWith(color: p.textSecondary),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ZoneBox extends StatelessWidget {
  const _ZoneBox({
    required this.label,
    required this.color,
    required this.height,
    this.widthFactor,
  });

  final String label;
  final Color color;
  final double height;
  final double? widthFactor;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      height: height,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: AppSizes.radius12,
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.labelSmall.copyWith(color: color, fontSize: 10),
      ),
    );
    return widthFactor != null ? FractionallySizedBox(widthFactor: widthFactor, child: box) : box;
  }
}
