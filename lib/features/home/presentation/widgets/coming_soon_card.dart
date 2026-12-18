import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../../core/widgets/countdown_timer.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../../concert/data/models/concert_model.dart';

/// Card konser "Segera Hadir" dengan countdown menuju waktu open ticket.
class ComingSoonCard extends StatelessWidget {
  const ComingSoonCard({super.key, required this.concert, required this.onTap});

  final ConcertModel concert;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return PressableScale(
      onTap: onTap,
      child: Container(
        width: 280,
        padding: const EdgeInsets.all(AppSizes.s12),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: AppSizes.radius20,
          border: Border.all(color: AppColors.accent.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            AppNetworkImage(
              url: concert.posterUrl,
              width: 84,
              height: 100,
              borderRadius: AppSizes.radius16,
            ),
            Gap.w12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    concert.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.titleSmall.copyWith(color: p.textPrimary),
                  ),
                  Gap.h4,
                  Text(
                    '${DateFormatter.short(concert.startDate)} • ${concert.city}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall.copyWith(color: p.textSecondary),
                  ),
                  Gap.h8,
                  Text(
                    'Open ticket dalam:',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: p.textMuted,
                      fontSize: 10,
                    ),
                  ),
                  Gap.h4,
                  CountdownBuilder(
                    target: concert.saleStart,
                    builder: (_, d) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.s8,
                        vertical: AppSizes.s4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.14),
                        borderRadius: AppSizes.radius12,
                      ),
                      child: Text(
                        '${d.inDays}h ${d.inHours.remainder(24)}j ${d.inMinutes.remainder(60)}m ${d.inSeconds.remainder(60)}d',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelSmall.copyWith(color: AppColors.accent),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
