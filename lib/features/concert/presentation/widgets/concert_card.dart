import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../data/models/concert_model.dart';
import 'concert_status_badge.dart';

/// Card vertikal konser untuk horizontal list di Home & grid di Explore.
class ConcertCard extends StatelessWidget {
  const ConcertCard({
    super.key,
    required this.concert,
    required this.onTap,
    this.width,
    this.heroPrefix = 'concert',
    this.showQuota = true,
  });

  final ConcertModel concert;
  final VoidCallback onTap;
  final double? width;
  final String heroPrefix;
  final bool showQuota;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final ratio = concert.soldRatio.clamp(0.0, 1.0);

    return PressableScale(
      onTap: onTap,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: AppSizes.radius20,
          border: Border.all(color: p.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 10,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: '${heroPrefix}_${concert.id}',
                    child: AppNetworkImage(url: concert.posterUrl),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(gradient: AppColors.posterOverlay),
                  ),
                  Positioned(
                    top: AppSizes.s12,
                    left: AppSizes.s12,
                    child: ConcertStatusBadge(status: concert.status, dense: true),
                  ),
                  Positioned(
                    top: AppSizes.s12,
                    right: AppSizes.s12,
                    child: GlassCard(
                      onDark: true,
                      borderRadius: AppSizes.radius12,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.s8,
                        vertical: AppSizes.s6,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            DateFormatter.monthShort(concert.startDate),
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.accent,
                              fontSize: 10,
                            ),
                          ),
                          Text(
                            DateFormatter.day(concert.startDate),
                            style: AppTextStyles.titleSmall.copyWith(color: AppColors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: AppSizes.s12,
                    bottom: AppSizes.s8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.s8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.black.withValues(alpha: 0.55),
                        borderRadius: AppSizes.radiusFull,
                      ),
                      child: Text(
                        concert.genre,
                        style: AppTextStyles.labelSmall.copyWith(color: AppColors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSizes.s12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    concert.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.titleMedium.copyWith(color: p.textPrimary),
                  ),
                  Gap.h4,
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 14, color: p.textMuted),
                      Gap.w4,
                      Expanded(
                        child: Text(
                          '${concert.venue}, ${concert.city}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall.copyWith(color: p.textSecondary),
                        ),
                      ),
                    ],
                  ),
                  if (showQuota && concert.status.canBuy && concert.totalQuota > 0) ...[
                    Gap.h12,
                    _QuotaBar(concert: concert, ratio: ratio),
                  ],
                  Gap.h12,
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Mulai dari',
                              style: AppTextStyles.labelSmall.copyWith(
                                color: p.textMuted,
                                fontSize: 10,
                              ),
                            ),
                            Text(
                              CurrencyFormatter.rupiah(concert.minPrice),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.titleSmall.copyWith(color: AppColors.secondary),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 32,
                        height: 32,
                        decoration: const BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: AppColors.white,
                        ),
                      ),
                    ],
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

/// Card horizontal konser untuk tampilan list di Explore & Rekomendasi Home.
class ConcertListTile extends StatelessWidget {
  const ConcertListTile({
    super.key,
    required this.concert,
    required this.onTap,
    this.heroPrefix = 'list',
  });

  final ConcertModel concert;
  final VoidCallback onTap;
  final String heroPrefix;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final ratio = concert.soldRatio.clamp(0.0, 1.0);

    return PressableScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSizes.s12),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: AppSizes.radius20,
          border: Border.all(color: p.border),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 104,
              height: 120,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: '${heroPrefix}_${concert.id}',
                    child: AppNetworkImage(
                      url: concert.posterUrl,
                      borderRadius: AppSizes.radius16,
                    ),
                  ),
                  Positioned(
                    left: AppSizes.s6,
                    top: AppSizes.s6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.black.withValues(alpha: 0.65),
                        borderRadius: AppSizes.radiusFull,
                      ),
                      child: Text(
                        concert.genre,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.white,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Gap.w12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(child: ConcertStatusBadge(status: concert.status, dense: true)),
                      Gap.w8,
                      Expanded(
                        child: Text(
                          DateFormatter.short(concert.startDate),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: AppTextStyles.labelSmall.copyWith(color: p.textMuted),
                        ),
                      ),
                    ],
                  ),
                  Gap.h8,
                  Text(
                    concert.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.titleMedium.copyWith(color: p.textPrimary),
                  ),
                  Gap.h4,
                  Text(
                    '${concert.venue}, ${concert.city}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall.copyWith(color: p.textSecondary),
                  ),
                  if (concert.status.canBuy && concert.totalQuota > 0) ...[
                    Gap.h8,
                    _QuotaBar(concert: concert, ratio: ratio),
                  ] else
                    Gap.h12,
                  Gap.h8,
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          CurrencyFormatter.rupiah(concert.minPrice),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleSmall.copyWith(color: AppColors.secondary),
                        ),
                      ),
                      Gap.w8,
                      Text(
                        concert.status.canBuy ? 'Beli Tiket →' : 'Detail →',
                        style: AppTextStyles.labelSmall.copyWith(color: AppColors.accent),
                      ),
                    ],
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

class _QuotaBar extends StatelessWidget {
  const _QuotaBar({required this.concert, required this.ratio});

  final ConcertModel concert;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isHot = ratio >= 0.75;
    final barColor = isHot ? AppColors.warning : AppColors.accent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                isHot ? 'Hampir habis' : 'Tersisa ${concert.remainingQuota} tiket',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.labelSmall.copyWith(
                  color: isHot ? AppColors.warning : p.textSecondary,
                  fontSize: 11,
                ),
              ),
            ),
            Gap.w4,
            Text(
              '${(ratio * 100).round()}%',
              style: AppTextStyles.labelSmall.copyWith(color: p.textMuted, fontSize: 10),
            ),
          ],
        ),
        Gap.h4,
        ClipRRect(
          borderRadius: AppSizes.radiusFull,
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 5,
            backgroundColor: p.surfaceAlt,
            valueColor: AlwaysStoppedAnimation(barColor),
          ),
        ),
      ],
    );
  }
}
