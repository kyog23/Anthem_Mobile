import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/gradient_background.dart';
import '../../../booking/presentation/providers/booking_providers.dart';

class PaymentSuccessPage extends ConsumerWidget {
  const PaymentSuccessPage({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final bookingAsync = ref.watch(bookingDetailProvider(bookingId));

    return Scaffold(
      body: GradientBackground(
        intensity: 1.1,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.pagePadding),
            child: Column(
              children: [
                const Spacer(),
                // Animasi centang sukses
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.4, end: 1),
                  duration: const Duration(milliseconds: 650),
                  curve: Curves.elasticOut,
                  builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
                  child: Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.success,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.success.withValues(alpha: 0.45),
                          blurRadius: 36,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.check_rounded, color: AppColors.white, size: 60),
                  ),
                ),
                Gap.h24,
                Text(
                  'Pembayaran Berhasil! 🎉',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.headlineLarge.copyWith(color: p.textPrimary),
                ),
                Gap.h8,
                Text(
                  'E-ticket kamu sudah aktif dan siap digunakan saat hari konser.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium.copyWith(color: p.textSecondary),
                ),
                Gap.h32,

                // Ringkasan Booking
                bookingAsync.when(
                  loading: () => const SizedBox.shrink(),
                  error: (_, _) => const SizedBox.shrink(),
                  data: (b) => GlassCard(
                    child: Column(
                      children: [
                        _DetailRow('Kode Booking', b.bookingCode, accent: true),
                        Gap.h12,
                        _DetailRow('Konser', b.concert.title),
                        Gap.h12,
                        _DetailRow('Tanggal', DateFormatter.short(b.concert.startDate)),
                        Gap.h12,
                        _DetailRow('Tiket', '${b.categoryName} × ${b.quantity}'),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: AppSizes.s12),
                          child: Divider(),
                        ),
                        _DetailRow(
                          'Total Dibayar',
                          CurrencyFormatter.rupiah(b.total),
                          bold: true,
                        ),
                      ],
                    ),
                  ),
                ),

                const Spacer(),
                AppButton(
                  label: 'Lihat E-Ticket',
                  icon: Icons.qr_code_2_rounded,
                  onPressed: () => context.go(RoutePaths.ticket(bookingId)),
                ),
                Gap.h12,
                AppButton.outline(
                  label: 'Kembali ke Beranda',
                  onPressed: () => context.go(RoutePaths.home),
                ),
                Gap.h12,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value, {this.accent = false, this.bold = false});

  final String label;
  final String value;
  final bool accent;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Text(label, style: AppTextStyles.bodySmall.copyWith(color: p.textSecondary)),
        Gap.w16,
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (bold ? AppTextStyles.titleMedium : AppTextStyles.labelLarge).copyWith(
              color: accent
                  ? AppColors.accent
                  : bold
                      ? AppColors.secondary
                      : p.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
