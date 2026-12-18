import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../data/models/booking_model.dart';

class BookingCard extends StatelessWidget {
  const BookingCard({super.key, required this.booking, required this.onTap});

  final BookingModel booking;
  final VoidCallback onTap;

  static Color _statusColor(BookingStatus s) => switch (s) {
        BookingStatus.paid => AppColors.success,
        BookingStatus.pending => AppColors.warning,
        BookingStatus.used => AppColors.accent,
        BookingStatus.expired || BookingStatus.cancelled => AppColors.error,
      };

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final statusColor = _statusColor(booking.status);

    return PressableScale(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: AppSizes.radius20,
          border: Border.all(color: p.border),
        ),
        padding: const EdgeInsets.all(AppSizes.s16),
        child: Column(
          children: [
            Row(
              children: [
                Text(
                  booking.bookingCode,
                  style: AppTextStyles.labelMedium.copyWith(color: AppColors.accent),
                ),
                const Spacer(),
                StatusBadge(label: booking.status.label, color: statusColor, dense: true),
              ],
            ),
            Gap.h12,
            Row(
              children: [
                AppNetworkImage(
                  url: booking.concert.posterUrl,
                  width: 76,
                  height: 84,
                  borderRadius: AppSizes.radius16,
                ),
                Gap.w12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.concert.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleMedium.copyWith(color: p.textPrimary),
                      ),
                      Gap.h4,
                      Row(
                        children: [
                          Icon(Icons.calendar_today_rounded, size: 13, color: p.textMuted),
                          Gap.w4,
                          Expanded(
                            child: Text(
                              '${DateFormatter.short(booking.concert.startDate)} • ${DateFormatter.time(booking.concert.startDate)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodySmall.copyWith(color: p.textSecondary),
                            ),
                          ),
                        ],
                      ),
                      Gap.h4,
                      Row(
                        children: [
                          Icon(Icons.confirmation_number_outlined, size: 13, color: p.textMuted),
                          Gap.w4,
                          Text(
                            '${booking.categoryName} • ${booking.quantity} tiket',
                            style: AppTextStyles.bodySmall.copyWith(color: p.textSecondary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSizes.s12),
              child: Divider(),
            ),
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Bayar',
                      style: AppTextStyles.labelSmall.copyWith(color: p.textMuted, fontSize: 10),
                    ),
                    Text(
                      CurrencyFormatter.rupiah(booking.total),
                      style: AppTextStyles.titleSmall.copyWith(color: p.textPrimary),
                    ),
                  ],
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.s16,
                    vertical: AppSizes.s8,
                  ),
                  decoration: BoxDecoration(
                    gradient: booking.status == BookingStatus.paid ||
                            booking.status == BookingStatus.pending
                        ? AppColors.primaryGradient
                        : null,
                    color: booking.status == BookingStatus.paid ||
                            booking.status == BookingStatus.pending
                        ? null
                        : p.surfaceAlt,
                    borderRadius: AppSizes.radiusFull,
                  ),
                  child: Text(
                    switch (booking.status) {
                      BookingStatus.paid => 'Lihat E-Ticket',
                      BookingStatus.pending => 'Bayar Sekarang',
                      BookingStatus.used => 'Lihat Tiket',
                      BookingStatus.expired || BookingStatus.cancelled => 'Detail',
                    },
                    style: AppTextStyles.labelSmall.copyWith(
                      color: booking.status == BookingStatus.paid ||
                              booking.status == BookingStatus.pending
                          ? AppColors.white
                          : p.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
