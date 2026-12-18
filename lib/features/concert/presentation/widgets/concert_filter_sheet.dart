import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../domain/entities/concert_filter.dart';
import '../providers/concert_providers.dart';

/// Bottom sheet filter konser (genre, kota, harga, rentang tanggal).
Future<ConcertFilter?> showConcertFilterSheet(BuildContext context, ConcertFilter initial) {
  return showModalBottomSheet<ConcertFilter>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _ConcertFilterSheet(initial: initial),
  );
}

class _ConcertFilterSheet extends ConsumerStatefulWidget {
  const _ConcertFilterSheet({required this.initial});

  final ConcertFilter initial;

  @override
  ConsumerState<_ConcertFilterSheet> createState() => _ConcertFilterSheetState();
}

class _ConcertFilterSheetState extends ConsumerState<_ConcertFilterSheet> {
  static const double _maxCap = 2000000;

  late String? _genre = widget.initial.genre;
  late String? _city = widget.initial.city;
  late RangeValues _price = RangeValues(
    (widget.initial.minPrice ?? 0).toDouble().clamp(0, _maxCap),
    (widget.initial.maxPrice ?? _maxCap).toDouble().clamp(0, _maxCap),
  );
  late DateTime? _dateFrom = widget.initial.dateFrom;
  late DateTime? _dateTo = widget.initial.dateTo;

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      initialDateRange: _dateFrom != null && _dateTo != null
          ? DateTimeRange(start: _dateFrom!, end: _dateTo!)
          : null,
    );
    if (picked != null) {
      setState(() {
        _dateFrom = picked.start;
        _dateTo = picked.end;
      });
    }
  }

  void _reset() {
    setState(() {
      _genre = null;
      _city = null;
      _price = const RangeValues(0, _maxCap);
      _dateFrom = null;
      _dateTo = null;
    });
  }

  void _apply() {
    final result = widget.initial.copyWith(
      genre: () => _genre,
      city: () => _city,
      minPrice: () => _price.start > 0 ? _price.start.round() : null,
      maxPrice: () => _price.end < _maxCap ? _price.end.round() : null,
      dateFrom: () => _dateFrom,
      dateTo: () => _dateTo,
    );
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final genres = (ref.watch(eventCategoriesProvider).value ?? const ['Semua'])
        .where((g) => g != 'Semua')
        .toList();
    final cities = ref.watch(eventCitiesProvider).value ?? const <String>[];

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      maxChildSize: 0.92,
      minChildSize: 0.5,
      builder: (_, scrollController) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding),
            child: Row(
              children: [
                Text(
                  'Filter Konser',
                  style: AppTextStyles.headlineSmall.copyWith(color: p.textPrimary),
                ),
                const Spacer(),
                TextButton(
                  onPressed: _reset,
                  child: Text(
                    'Reset',
                    style: AppTextStyles.labelMedium.copyWith(color: AppColors.secondary),
                  ),
                ),
              ],
            ),
          ),
          Gap.h8,
          const Divider(),
          Expanded(
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.all(AppSizes.pagePadding),
              children: [
                if (genres.isNotEmpty) ...[
                  Text('Kategori', style: AppTextStyles.titleSmall.copyWith(color: p.textPrimary)),
                  Gap.h12,
                  Wrap(
                    spacing: AppSizes.s8,
                    runSpacing: AppSizes.s8,
                    children: genres
                        .map(
                          (g) => _FilterChip(
                            label: g,
                            selected: _genre == g,
                            onTap: () => setState(() => _genre = _genre == g ? null : g),
                          ),
                        )
                        .toList(),
                  ),
                  Gap.h24,
                ],
                if (cities.isNotEmpty) ...[
                  Text('Kota', style: AppTextStyles.titleSmall.copyWith(color: p.textPrimary)),
                  Gap.h12,
                  Wrap(
                    spacing: AppSizes.s8,
                    runSpacing: AppSizes.s8,
                    children: cities
                        .map(
                          (c) => _FilterChip(
                            label: c,
                            selected: _city == c,
                            onTap: () => setState(() => _city = _city == c ? null : c),
                          ),
                        )
                        .toList(),
                  ),
                  Gap.h24,
                ],
                Row(
                  children: [
                    Text(
                      'Rentang Harga Mulai',
                      style: AppTextStyles.titleSmall.copyWith(color: p.textPrimary),
                    ),
                    const Spacer(),
                    Text(
                      '${CurrencyFormatter.rupiah(_price.start)} – ${CurrencyFormatter.rupiah(_price.end)}',
                      style: AppTextStyles.labelSmall.copyWith(color: AppColors.accent),
                    ),
                  ],
                ),
                Gap.h8,
                RangeSlider(
                  values: _price,
                  min: 0,
                  max: _maxCap,
                  divisions: 20,
                  activeColor: AppColors.primary,
                  inactiveColor: p.surfaceAlt,
                  onChanged: (v) => setState(() => _price = v),
                ),
                Gap.h20,
                Text(
                  'Rentang Tanggal',
                  style: AppTextStyles.titleSmall.copyWith(color: p.textPrimary),
                ),
                Gap.h12,
                InkWell(
                  onTap: _pickDates,
                  borderRadius: AppSizes.radius16,
                  child: Container(
                    padding: const EdgeInsets.all(AppSizes.s16),
                    decoration: BoxDecoration(
                      color: p.surfaceAlt,
                      borderRadius: AppSizes.radius16,
                      border: Border.all(color: p.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.date_range_rounded, color: AppColors.primary),
                        Gap.w12,
                        Expanded(
                          child: Text(
                            _dateFrom != null && _dateTo != null
                                ? '${DateFormatter.short(_dateFrom!)}  –  ${DateFormatter.short(_dateTo!)}'
                                : 'Pilih rentang tanggal konser',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: _dateFrom != null ? p.textPrimary : p.textMuted,
                            ),
                          ),
                        ),
                        if (_dateFrom != null)
                          GestureDetector(
                            onTap: () => setState(() {
                              _dateFrom = null;
                              _dateTo = null;
                            }),
                            child: Icon(Icons.close_rounded, size: 18, color: p.textMuted),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.pagePadding),
              child: AppButton(label: 'Terapkan Filter', onPressed: _apply),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppSizes.fast,
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16, vertical: AppSizes.s8),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.primaryGradient : null,
          color: selected ? null : p.surfaceAlt,
          borderRadius: AppSizes.radiusFull,
          border: Border.all(color: selected ? AppColors.transparent : p.border),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelMedium.copyWith(
            color: selected ? AppColors.white : p.textSecondary,
          ),
        ),
      ),
    );
  }
}
