import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/countdown_timer.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../../../mock/mock_database.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../booking/domain/entities/create_booking_request.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../../concert/data/models/concert_model.dart';
import '../../../concert/data/models/ticket_category_model.dart';
import '../../../concert/presentation/providers/concert_providers.dart';

class BuyTicketPage extends ConsumerStatefulWidget {
  const BuyTicketPage({super.key, required this.concertId});

  final String concertId;

  @override
  ConsumerState<BuyTicketPage> createState() => _BuyTicketPageState();
}

class _BuyTicketPageState extends ConsumerState<BuyTicketPage> {
  final _formKey = GlobalKey<FormState>();
  late final DateTime _reservationDeadline = DateTime.now().add(Env.reservationTime);

  String? _selectedCategoryId;
  int _qty = 1;
  bool _submitting = false;

  final List<TextEditingController> _nameControllers = [TextEditingController()];
  final List<TextEditingController> _nikControllers = [TextEditingController()];

  void _syncHolderControllers(int count) {
    while (_nameControllers.length < count) {
      _nameControllers.add(TextEditingController());
      _nikControllers.add(TextEditingController());
    }
    while (_nameControllers.length > count) {
      _nameControllers.removeLast().dispose();
      _nikControllers.removeLast().dispose();
    }
  }

  void _selectCategory(TicketCategoryModel cat) {
    if (!cat.isAvailable) return;
    final maxAllowed = min(cat.maxPerUser, cat.remaining);
    setState(() {
      _selectedCategoryId = cat.id;
      if (_qty > maxAllowed) {
        _qty = max(1, maxAllowed);
        _syncHolderControllers(_qty);
      }
    });
  }

  void _changeQty(int delta, int maxAllowed) {
    final next = (_qty + delta).clamp(1, maxAllowed);
    if (next == _qty) return;
    setState(() {
      _qty = next;
      _syncHolderControllers(_qty);
    });
  }

  void _fillMyData() {
    final user = ref.read(authProvider).user;
    if (user == null) return;
    _nameControllers.first.text = user.fullName;
    if (_nikControllers.first.text.isEmpty) {
      _nikControllers.first.text = '3171011205980001';
    }
  }

  Future<void> _submit(ConcertModel concert, TicketCategoryModel selected) async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      showAppSnackBar(context, 'Lengkapi data semua pemegang tiket ya', type: SnackType.error);
      return;
    }

    setState(() => _submitting = true);
    try {
      final holders = [
        for (var i = 0; i < _qty; i++)
          TicketHolder(
            name: _nameControllers[i].text.trim(),
            idNumber: _nikControllers[i].text.trim(),
          ),
      ];
      final booking = await ref.read(bookingRepositoryProvider).createBooking(
            CreateBookingRequest(
              concertId: concert.id,
              ticketCategoryId: selected.id,
              holders: holders,
              concert: concert,
              ticketCategory: selected,
            ),
          );
      ref.invalidate(myBookingsProvider);
      if (mounted) context.pushReplacement(RoutePaths.pay(booking.id));
    } catch (e) {
      if (mounted) showAppSnackBar(context, e.toString(), type: SnackType.error);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  void dispose() {
    for (final c in [..._nameControllers, ..._nikControllers]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final concertAsync = ref.watch(concertDetailProvider(widget.concertId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Tiket'),
        leading: Center(
          child: AppIconButton(
            icon: Icons.arrow_back_rounded,
            size: 40,
            onTap: () => context.pop(),
          ),
        ),
      ),
      body: concertAsync.when(
        loading: () => const ShimmerList(count: 4),
        error: (e, _) => ErrorState(
          message: e.toString(),
          onRetry: () => ref.invalidate(concertDetailProvider(widget.concertId)),
        ),
        data: (concert) {
          final available = concert.ticketCategories.where((c) => c.isAvailable).toList();
          if (available.isEmpty) {
            return const ErrorState(
              message: 'Belum ada kategori tiket yang tersedia untuk dibeli saat ini.',
            );
          }
          final selected = concert.ticketCategories.firstWhere(
            (c) => c.id == _selectedCategoryId && c.isAvailable,
            orElse: () => available.first,
          );
          final maxAllowed = min(selected.maxPerUser, selected.remaining);
          final subtotal = selected.price * _qty;
          final serviceFee = Env.useMock ? MockDatabase.serviceFee(subtotal) : 0;
          final tax = Env.useMock ? MockDatabase.taxOf(subtotal) : 0;
          final total = subtotal + serviceFee + tax;

          return Column(
            children: [
              // Banner Timer Reservasi
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.pagePadding,
                  vertical: AppSizes.s12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.14),
                  border: Border(
                    bottom: BorderSide(color: AppColors.warning.withValues(alpha: 0.3)),
                  ),
                ),
                child: CountdownBuilder(
                  target: _reservationDeadline,
                  onFinished: () {
                    if (!mounted) return;
                    showAppSnackBar(
                      context,
                      'Waktu reservasi habis. Silakan pilih tiket kembali.',
                      type: SnackType.error,
                    );
                    context.pop();
                  },
                  builder: (_, d) => Row(
                    children: [
                      const Icon(Icons.timer_rounded, color: AppColors.warning, size: 18),
                      Gap.w8,
                      Expanded(
                        child: Text(
                          'Selesaikan pemesanan sebelum waktu habis',
                          style: AppTextStyles.bodySmall.copyWith(color: p.textPrimary),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.s12,
                          vertical: AppSizes.s4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.warning,
                          borderRadius: AppSizes.radiusFull,
                        ),
                        child: Text(
                          DateFormatter.countdown(d),
                          style: AppTextStyles.labelSmall.copyWith(color: AppColors.darkBackground),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Isi Scrollable
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSizes.pagePadding,
                      AppSizes.s16,
                      AppSizes.pagePadding,
                      AppSizes.s24,
                    ),
                    children: [
                      // Ringkasan Konser Mini
                      AppCard(
                        padding: const EdgeInsets.all(AppSizes.s12),
                        child: Row(
                          children: [
                            AppNetworkImage(
                              url: concert.posterUrl,
                              width: 64,
                              height: 64,
                              borderRadius: AppSizes.radius12,
                            ),
                            Gap.w12,
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    concert.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.titleSmall.copyWith(color: p.textPrimary),
                                  ),
                                  Gap.h4,
                                  Text(
                                    '${DateFormatter.short(concert.startDate)} • ${concert.venue}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.bodySmall.copyWith(color: p.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Gap.h24,

                      // 1. Pilih Kategori Tiket
                      Text(
                        '1. Pilih Kategori Tiket',
                        style: AppTextStyles.titleMedium.copyWith(color: p.textPrimary),
                      ),
                      Gap.h12,
                      for (final cat in concert.ticketCategories) ...[
                        _CategoryCard(
                          category: cat,
                          selected: cat.id == selected.id,
                          onTap: () => _selectCategory(cat),
                        ),
                        Gap.h12,
                      ],
                      Gap.h12,

                      // 2. Jumlah Tiket
                      Text(
                        '2. Jumlah Tiket',
                        style: AppTextStyles.titleMedium.copyWith(color: p.textPrimary),
                      ),
                      Gap.h12,
                      AppCard(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    selected.name,
                                    style: AppTextStyles.titleSmall.copyWith(color: p.textPrimary),
                                  ),
                                  Gap.h4,
                                  Text(
                                    'Maks. $maxAllowed tiket per akun',
                                    style: AppTextStyles.bodySmall.copyWith(color: p.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            _StepperButton(
                              icon: Icons.remove_rounded,
                              enabled: _qty > 1,
                              onTap: () => _changeQty(-1, maxAllowed),
                            ),
                            SizedBox(
                              width: 44,
                              child: Text(
                                '$_qty',
                                textAlign: TextAlign.center,
                                style: AppTextStyles.titleLarge.copyWith(color: p.textPrimary),
                              ),
                            ),
                            _StepperButton(
                              icon: Icons.add_rounded,
                              enabled: _qty < maxAllowed,
                              onTap: () => _changeQty(1, maxAllowed),
                            ),
                          ],
                        ),
                      ),
                      Gap.h24,

                      // 3. Data Pemegang Tiket
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '3. Data Pemegang Tiket',
                              style: AppTextStyles.titleMedium.copyWith(color: p.textPrimary),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _fillMyData,
                            icon: const Icon(Icons.auto_fix_high_rounded, size: 16),
                            label: const Text('Data Saya'),
                          ),
                        ],
                      ),
                      Gap.h8,
                      for (var i = 0; i < _qty; i++) ...[
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSizes.s12,
                                      vertical: AppSizes.s4,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: AppColors.primaryGradient,
                                      borderRadius: AppSizes.radiusFull,
                                    ),
                                    child: Text(
                                      'Tiket #${i + 1} • ${selected.name}',
                                      style: AppTextStyles.labelSmall.copyWith(
                                        color: AppColors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Gap.h16,
                              AppTextField(
                                controller: _nameControllers[i],
                                label: 'Nama Lengkap (sesuai KTP)',
                                hint: 'Contoh: Raka Pratama',
                                prefixIcon: Icons.badge_outlined,
                                textCapitalization: TextCapitalization.words,
                                validator: Validators.name,
                              ),
                              Gap.h16,
                              AppTextField(
                                controller: _nikControllers[i],
                                label: 'NIK (16 digit)',
                                hint: '3171xxxxxxxxxxxx',
                                prefixIcon: Icons.credit_card_outlined,
                                keyboardType: TextInputType.number,
                                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                maxLength: 16,
                                validator: Validators.nik,
                              ),
                            ],
                          ),
                        ),
                        Gap.h12,
                      ],
                      Gap.h12,

                      // 4. Ringkasan Harga Live
                      Text(
                        '4. Ringkasan Harga',
                        style: AppTextStyles.titleMedium.copyWith(color: p.textPrimary),
                      ),
                      Gap.h12,
                      AppCard(
                        child: Column(
                          children: [
                            _PriceLine(
                              label: '${selected.name} × $_qty',
                              value: CurrencyFormatter.rupiah(subtotal),
                            ),
                            if (serviceFee > 0) ...[
                              Gap.h8,
                              _PriceLine(
                                label: 'Biaya Layanan',
                                value: CurrencyFormatter.rupiah(serviceFee),
                              ),
                            ],
                            if (tax > 0) ...[
                              Gap.h8,
                              _PriceLine(
                                label: 'Pajak',
                                value: CurrencyFormatter.rupiah(tax),
                              ),
                            ],
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: AppSizes.s12),
                              child: Divider(),
                            ),
                            Row(
                              children: [
                                Text(
                                  'Total Sementara',
                                  style: AppTextStyles.titleMedium.copyWith(color: p.textPrimary),
                                ),
                                const Spacer(),
                                Text(
                                  CurrencyFormatter.rupiah(total),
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
              ),

              // Sticky Bottom CTA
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
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total ($_qty tiket)',
                              style: AppTextStyles.bodySmall.copyWith(color: p.textSecondary),
                            ),
                            Text(
                              CurrencyFormatter.rupiah(total),
                              style: AppTextStyles.titleLarge.copyWith(color: AppColors.secondary),
                            ),
                          ],
                        ),
                      ),
                      Gap.w16,
                      Expanded(
                        child: AppButton(
                          label: 'Lanjut Bayar',
                          isLoading: _submitting,
                          onPressed: () => _submit(concert, selected),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final TicketCategoryModel category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final disabled = !category.isAvailable;

    return Opacity(
      opacity: disabled ? 0.5 : 1,
      child: PressableScale(
        enabled: !disabled,
        onTap: onTap,
        child: AppCard(
          highlighted: selected,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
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
                  Gap.w12,
                  Expanded(
                    child: Text(
                      category.name,
                      style: AppTextStyles.titleMedium.copyWith(color: p.textPrimary),
                    ),
                  ),
                  Text(
                    CurrencyFormatter.rupiah(category.price),
                    style: AppTextStyles.titleMedium.copyWith(
                      color: disabled ? p.textMuted : AppColors.secondary,
                    ),
                  ),
                ],
              ),
              Gap.h8,
              Row(
                children: [
                  Expanded(
                    child: Text(
                      category.description,
                      style: AppTextStyles.bodySmall.copyWith(color: p.textSecondary),
                    ),
                  ),
                  Gap.w8,
                  Text(
                    disabled
                        ? (category.unavailableReason ?? 'Tidak Tersedia')
                        : 'Tersisa ${category.remaining}',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: disabled
                          ? AppColors.error
                          : category.isAlmostGone
                              ? AppColors.warning
                              : AppColors.success,
                    ),
                  ),
                ],
              ),
              if (category.benefits.isNotEmpty) ...[
                Gap.h12,
                Wrap(
                  spacing: AppSizes.s6,
                  runSpacing: AppSizes.s6,
                  children: category.benefits
                      .map(
                        (b) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.s8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: p.surfaceAlt,
                            borderRadius: AppSizes.radiusFull,
                          ),
                          child: Text(
                            '✓ $b',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: p.textSecondary,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return PressableScale(
      enabled: enabled,
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          gradient: enabled ? AppColors.primaryGradient : null,
          color: enabled ? null : p.surfaceAlt,
          borderRadius: AppSizes.radius12,
        ),
        child: Icon(icon, size: 20, color: enabled ? AppColors.white : p.textMuted),
      ),
    );
  }
}

class _PriceLine extends StatelessWidget {
  const _PriceLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Text(label, style: AppTextStyles.bodyMedium.copyWith(color: p.textSecondary)),
        const Spacer(),
        Text(value, style: AppTextStyles.labelLarge.copyWith(color: p.textPrimary)),
      ],
    );
  }
}
