import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/env.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/snackbar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../../booking/data/models/booking_model.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../../concert/presentation/providers/concert_providers.dart';
import '../../data/models/payment_method_model.dart';
import '../providers/payment_providers.dart';
import '../widgets/payment_method_tile.dart';

class PaymentPage extends ConsumerStatefulWidget {
  const PaymentPage({super.key, required this.bookingId});

  final String bookingId;

  @override
  ConsumerState<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends ConsumerState<PaymentPage> {
  final _promo = TextEditingController();
  String? _selectedCode;
  String? _appliedPromo;
  int _discount = 0;
  bool _checkingPromo = false;
  bool _submitting = false;

  Future<void> _applyPromo(int subtotal) async {
    final code = _promo.text.trim().toUpperCase();
    if (code.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() => _checkingPromo = true);
    try {
      final disc = await ref
          .read(paymentRepositoryProvider)
          .applyPromo(code: code, subtotal: subtotal);
      setState(() {
        _appliedPromo = code;
        _discount = disc;
      });
      if (mounted) {
        showAppSnackBar(
          context,
          'Promo $code aktif! Hemat ${CurrencyFormatter.rupiah(disc)} 🎉',
          type: SnackType.success,
        );
      }
    } catch (e) {
      if (mounted) showAppSnackBar(context, e.toString(), type: SnackType.error);
    } finally {
      if (mounted) setState(() => _checkingPromo = false);
    }
  }

  void _removePromo() {
    setState(() {
      _appliedPromo = null;
      _discount = 0;
      _promo.clear();
    });
  }

  Future<void> _pay(BookingModel booking, PaymentMethodModel method) async {
    setState(() => _submitting = true);
    try {
      final updated = await ref.read(paymentRepositoryProvider).createPayment(
            bookingId: booking.id,
            methodCode: method.code,
            promoCode: _appliedPromo,
          );
      ref.invalidate(bookingDetailProvider(booking.id));
      ref.invalidate(myBookingsProvider);
      ref.invalidate(allConcertsProvider);
      ref.invalidate(concertDetailProvider(booking.concert.routeKey));
      if (!mounted) return;
      if (updated.status == BookingStatus.paid) {
        context.go(RoutePaths.success(booking.id));
      } else {
        context.pushReplacement(RoutePaths.waiting(booking.id));
      }
    } catch (e) {
      if (mounted) showAppSnackBar(context, e.toString(), type: SnackType.error);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  void dispose() {
    _promo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final bookingAsync = ref.watch(bookingDetailProvider(widget.bookingId));
    final methodsAsync = ref.watch(paymentMethodsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pembayaran'),
        leading: Center(
          child: AppIconButton(
            icon: Icons.arrow_back_rounded,
            size: 40,
            onTap: () => context.canPop() ? context.pop() : context.go(RoutePaths.bookings),
          ),
        ),
      ),
      body: bookingAsync.when(
        loading: () => const ShimmerList(count: 4),
        error: (e, _) => ErrorState(
          message: e.toString(),
          onRetry: () => ref.invalidate(bookingDetailProvider(widget.bookingId)),
        ),
        data: (booking) => methodsAsync.when(
          loading: () => const ShimmerList(count: 4),
          error: (e, _) => ErrorState(
            message: e.toString(),
            onRetry: () => ref.invalidate(paymentMethodsProvider),
          ),
          data: (methods) {
            final selected = methods.firstWhere(
              (m) => m.code == _selectedCode,
              orElse: () => methods.first,
            );
            final grandTotal =
                booking.subtotal + booking.serviceFee + booking.tax + selected.fee - _discount;

            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSizes.pagePadding,
                      AppSizes.s12,
                      AppSizes.pagePadding,
                      AppSizes.s24,
                    ),
                    children: [
                      // Ringkasan Pesanan
                      AppCard(
                        child: Row(
                          children: [
                            AppNetworkImage(
                              url: booking.concert.posterUrl,
                              width: 72,
                              height: 72,
                              borderRadius: AppSizes.radius12,
                            ),
                            Gap.w12,
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    booking.bookingCode,
                                    style: AppTextStyles.labelSmall.copyWith(
                                      color: AppColors.accent,
                                    ),
                                  ),
                                  Gap.h4,
                                  Text(
                                    booking.concert.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.titleSmall.copyWith(color: p.textPrimary),
                                  ),
                                  Gap.h4,
                                  Text(
                                    '${booking.categoryName} × ${booking.quantity} • ${DateFormatter.short(booking.concert.startDate)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: p.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Gap.h20,

                      // Kode Promo (hanya saat mode mock / jika backend mendukung)
                      if (Env.useMock) ...[
                        Text(
                          'Kode Promo / Voucher',
                          style: AppTextStyles.titleMedium.copyWith(color: p.textPrimary),
                        ),
                        Gap.h8,
                        if (_appliedPromo != null)
                          Container(
                            padding: const EdgeInsets.all(AppSizes.s12),
                            decoration: BoxDecoration(
                              color: AppColors.success.withValues(alpha: 0.14),
                              borderRadius: AppSizes.radius16,
                              border: Border.all(color: AppColors.success.withValues(alpha: 0.4)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.local_offer_rounded, color: AppColors.success),
                                Gap.w12,
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Voucher $_appliedPromo terpasang',
                                        style: AppTextStyles.titleSmall.copyWith(
                                          color: AppColors.success,
                                        ),
                                      ),
                                      Text(
                                        'Hemat ${CurrencyFormatter.rupiah(_discount)}',
                                        style: AppTextStyles.bodySmall.copyWith(
                                          color: p.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: _removePromo,
                                  icon: Icon(Icons.close_rounded, color: p.textSecondary),
                                ),
                              ],
                            ),
                          )
                        else ...[
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _promo,
                                  textCapitalization: TextCapitalization.characters,
                                  style: AppTextStyles.bodyMedium.copyWith(color: p.textPrimary),
                                  decoration: const InputDecoration(
                                    hintText: 'Masukkan kode (coba: AFTERTIX10)',
                                    prefixIcon: Icon(Icons.confirmation_number_outlined),
                                  ),
                                ),
                              ),
                              Gap.w8,
                              AppButton(
                                label: 'Pakai',
                                expand: false,
                                isLoading: _checkingPromo,
                                onPressed: () => _applyPromo(booking.subtotal),
                              ),
                            ],
                          ),
                        ],
                        Gap.h24,
                      ],

                      // Pilihan Metode Pembayaran (dikelompokkan per tipe)
                      Text(
                        'Pilih Metode Pembayaran',
                        style: AppTextStyles.titleMedium.copyWith(color: p.textPrimary),
                      ),
                      Gap.h12,
                      for (final type in PaymentType.values) ...[
                        _MethodGroup(
                          type: type,
                          methods: methods.where((m) => m.type == type).toList(),
                          selectedCode: selected.code,
                          onSelect: (code) => setState(() => _selectedCode = code),
                        ),
                        Gap.h16,
                      ],

                      // Rincian Pembayaran
                      Text(
                        'Rincian Pembayaran',
                        style: AppTextStyles.titleMedium.copyWith(color: p.textPrimary),
                      ),
                      Gap.h12,
                      AppCard(
                        child: Column(
                          children: [
                            _Row(
                              'Subtotal Tiket (${booking.quantity}x)',
                              CurrencyFormatter.rupiah(booking.subtotal),
                            ),
                            if (booking.serviceFee > 0) ...[
                              Gap.h8,
                              _Row('Biaya Layanan', CurrencyFormatter.rupiah(booking.serviceFee)),
                            ],
                            if (booking.tax > 0) ...[
                              Gap.h8,
                              _Row('Pajak', CurrencyFormatter.rupiah(booking.tax)),
                            ],
                            if (selected.fee > 0) ...[
                              Gap.h8,
                              _Row(
                                'Biaya Pembayaran (${selected.name.split(' ').first})',
                                CurrencyFormatter.rupiah(selected.fee),
                              ),
                            ],
                            if (_discount > 0) ...[
                              Gap.h8,
                              _Row(
                                'Diskon Promo ($_appliedPromo)',
                                '-${CurrencyFormatter.rupiah(_discount)}',
                                valueColor: AppColors.success,
                              ),
                            ],
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: AppSizes.s12),
                              child: Divider(),
                            ),
                            Row(
                              children: [
                                Text(
                                  'Total Bayar',
                                  style: AppTextStyles.titleMedium.copyWith(color: p.textPrimary),
                                ),
                                const Spacer(),
                                Text(
                                  CurrencyFormatter.rupiah(grandTotal),
                                  style: AppTextStyles.titleLarge.copyWith(
                                    color: AppColors.secondary,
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

                // Sticky Bottom Pay Button
                Container(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.pagePadding,
                    AppSizes.s16,
                    AppSizes.pagePadding,
                    AppSizes.s16,
                  ),
                  decoration: BoxDecoration(
                    color: p.surface,
                    border: Border(top: BorderSide(color: p.border)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: AppButton(
                      label: 'Bayar Sekarang • ${CurrencyFormatter.rupiah(grandTotal)}',
                      icon: Icons.lock_outline_rounded,
                      isLoading: _submitting,
                      onPressed: () => _pay(booking, selected),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _MethodGroup extends StatelessWidget {
  const _MethodGroup({
    required this.type,
    required this.methods,
    required this.selectedCode,
    required this.onSelect,
  });

  final PaymentType type;
  final List<PaymentMethodModel> methods;
  final String selectedCode;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (methods.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(type.icon, size: 18, color: AppColors.accent),
            Gap.w8,
            Text(type.label, style: AppTextStyles.labelLarge.copyWith(color: p.textSecondary)),
          ],
        ),
        Gap.h8,
        for (final m in methods) ...[
          PaymentMethodTile(
            method: m,
            selected: m.code == selectedCode,
            onTap: () => onSelect(m.code),
          ),
          Gap.h8,
        ],
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Expanded(
          child: Text(label, style: AppTextStyles.bodyMedium.copyWith(color: p.textSecondary)),
        ),
        Text(
          value,
          style: AppTextStyles.labelLarge.copyWith(color: valueColor ?? p.textPrimary),
        ),
      ],
    );
  }
}
