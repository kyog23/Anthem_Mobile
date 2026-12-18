import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/snackbar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/countdown_timer.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../../booking/data/models/booking_model.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../../concert/presentation/providers/concert_providers.dart';
import '../../data/models/payment_method_model.dart';
import '../providers/payment_providers.dart';

class PaymentWaitingPage extends ConsumerStatefulWidget {
  const PaymentWaitingPage({super.key, required this.bookingId});

  final String bookingId;

  @override
  ConsumerState<PaymentWaitingPage> createState() => _PaymentWaitingPageState();
}

class _PaymentWaitingPageState extends ConsumerState<PaymentWaitingPage> {
  bool _checking = false;

  void _copy(String value, String label) {
    Clipboard.setData(ClipboardData(text: value));
    showAppSnackBar(context, '$label berhasil disalin 📋', type: SnackType.success);
  }

  Future<void> _checkStatus(BookingModel booking) async {
    setState(() => _checking = true);
    try {
      final updated = await ref.read(paymentRepositoryProvider).checkPaymentStatus(booking.id);
      ref.invalidate(bookingDetailProvider(booking.id));
      ref.invalidate(myBookingsProvider);
      ref.invalidate(allConcertsProvider);
      ref.invalidate(concertDetailProvider(booking.concert.routeKey));
      if (!mounted) return;
      if (updated.status == BookingStatus.paid) {
        context.go(RoutePaths.success(booking.id));
      } else {
        showAppSnackBar(context, 'Pembayaran belum diterima. Coba lagi sebentar ya.');
      }
    } catch (e) {
      if (mounted) showAppSnackBar(context, e.toString(), type: SnackType.error);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _cancel(BookingModel booking) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Batalkan Pesanan?'),
        content: const Text(
          'Tiket yang direservasi akan dilepas kembali dan pesanan tidak bisa dilanjutkan.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Tidak')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Batalkan', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await ref.read(bookingRepositoryProvider).cancelBooking(booking.id);
    ref.invalidate(myBookingsProvider);
    if (mounted) {
      showAppSnackBar(context, 'Pesanan dibatalkan');
      context.go(RoutePaths.bookings);
    }
  }

  List<String> _instructions(PaymentType? type) => switch (type) {
        PaymentType.qris => [
            'Buka aplikasi e-wallet atau mobile banking yang mendukung QRIS.',
            'Pilih menu Scan / Bayar QR lalu pindai QR Code di atas.',
            'Periksa nama merchant "Aftertix" dan nominal pembayaran.',
            'Masukkan PIN untuk menyelesaikan transaksi.',
          ],
        PaymentType.ewallet => [
            'Buka aplikasi e-wallet yang kamu pilih.',
            'Konfirmasi notifikasi tagihan dari Aftertix.',
            'Pastikan saldo mencukupi lalu masukkan PIN keamanan.',
          ],
        PaymentType.card => [
            'Pastikan fitur transaksi online (3DS) aktif pada kartumu.',
            'Masukkan kode OTP yang dikirim melalui SMS/aplikasi bank.',
            'Tunggu konfirmasi pembayaran berhasil.',
          ],
        _ => [
            'Buka aplikasi mobile banking atau ATM bank tujuan.',
            'Pilih menu Transfer > Virtual Account.',
            'Masukkan nomor Virtual Account di atas lalu periksa tagihan.',
            'Konfirmasi pembayaran dengan PIN / m-Token.',
          ],
      };

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final bookingAsync = ref.watch(bookingDetailProvider(widget.bookingId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Menunggu Pembayaran'),
        leading: Center(
          child: AppIconButton(
            icon: Icons.close_rounded,
            size: 40,
            onTap: () => context.go(RoutePaths.bookings),
          ),
        ),
      ),
      body: bookingAsync.when(
        loading: () => const ShimmerList(count: 3),
        error: (e, _) => ErrorState(
          message: e.toString(),
          onRetry: () => ref.invalidate(bookingDetailProvider(widget.bookingId)),
        ),
        data: (booking) {
          final method = booking.paymentMethod;
          final deadline = booking.paymentDeadline ?? DateTime.now().add(const Duration(hours: 1));
          final code = booking.paymentCode ?? booking.bookingCode;

          return ListView(
            padding: const EdgeInsets.all(AppSizes.pagePadding),
            children: [
              // Countdown Batas Pembayaran
              Container(
                padding: const EdgeInsets.all(AppSizes.s20),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: AppSizes.radius24,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.35),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      'Selesaikan pembayaran dalam',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.white.withValues(alpha: 0.85),
                      ),
                    ),
                    Gap.h8,
                    CountdownBuilder(
                      target: deadline,
                      builder: (_, d) => Text(
                        DateFormatter.countdown(d),
                        style: AppTextStyles.displayMedium.copyWith(
                          color: AppColors.white,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                    Gap.h8,
                    Text(
                      'Batas akhir: ${DateFormatter.dateTime(deadline)} WIB',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              Gap.h20,

              // Detail Kode VA / QRIS / Nominal
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          method?.type.icon ?? Icons.payments_rounded,
                          color: AppColors.accent,
                        ),
                        Gap.w8,
                        Expanded(
                          child: Text(
                            method?.name ?? 'Virtual Account',
                            style: AppTextStyles.titleMedium.copyWith(color: p.textPrimary),
                          ),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSizes.s16),
                      child: Divider(),
                    ),
                    if (method?.type == PaymentType.qris) ...[
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(AppSizes.s16),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: AppSizes.radius20,
                          ),
                          child: QrImageView(
                            data: code,
                            size: 200,
                            backgroundColor: AppColors.white,
                          ),
                        ),
                      ),
                      Gap.h12,
                      Center(
                        child: Text(
                          'Scan QRIS di atas untuk membayar',
                          style: AppTextStyles.bodySmall.copyWith(color: p.textSecondary),
                        ),
                      ),
                    ] else ...[
                      Text(
                        method?.type == PaymentType.va ? 'Nomor Virtual Account' : 'Kode Pembayaran',
                        style: AppTextStyles.bodySmall.copyWith(color: p.textSecondary),
                      ),
                      Gap.h4,
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              code,
                              style: AppTextStyles.titleLarge.copyWith(
                                color: p.textPrimary,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => _copy(code, 'Kode pembayaran'),
                            icon: const Icon(Icons.copy_rounded, size: 16),
                            label: const Text('Salin'),
                          ),
                        ],
                      ),
                    ],
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSizes.s12),
                      child: Divider(),
                    ),
                    Text(
                      'Total Pembayaran',
                      style: AppTextStyles.bodySmall.copyWith(color: p.textSecondary),
                    ),
                    Gap.h4,
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            CurrencyFormatter.rupiah(booking.total),
                            style: AppTextStyles.headlineSmall.copyWith(color: AppColors.secondary),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => _copy('${booking.total}', 'Nominal'),
                          icon: const Icon(Icons.copy_rounded, size: 16),
                          label: const Text('Salin'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Gap.h16,

              // Accordion Cara Pembayaran
              AppCard(
                padding: EdgeInsets.zero,
                child: ExpansionTile(
                  initiallyExpanded: true,
                  shape: const RoundedRectangleBorder(borderRadius: AppSizes.radius20),
                  title: Text(
                    'Cara Pembayaran',
                    style: AppTextStyles.titleMedium.copyWith(color: p.textPrimary),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(
                    AppSizes.s16,
                    0,
                    AppSizes.s16,
                    AppSizes.s16,
                  ),
                  children: [
                    for (var i = 0; i < _instructions(method?.type).length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSizes.s8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 22,
                              height: 22,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.16),
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${i + 1}',
                                style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary),
                              ),
                            ),
                            Gap.w12,
                            Expanded(
                              child: Text(
                                _instructions(method?.type)[i],
                                style: AppTextStyles.bodySmall.copyWith(color: p.textSecondary),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              Gap.h24,

              // Tombol Konfirmasi / Simulasi Sukses
              AppButton(
                label: 'Saya Sudah Bayar • Cek Status',
                icon: Icons.verified_rounded,
                isLoading: _checking,
                onPressed: () => _checkStatus(booking),
              ),
              Gap.h12,
              AppButton.outline(
                label: 'Cek Nanti di Tiket Saya',
                onPressed: () => context.go(RoutePaths.bookings),
              ),
              Gap.h8,
              TextButton(
                onPressed: () => _cancel(booking),
                child: Text(
                  'Batalkan Pesanan',
                  style: AppTextStyles.labelMedium.copyWith(color: AppColors.error),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
