import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../domain/entities/concert_filter.dart';
import '../providers/concert_providers.dart';
import '../widgets/concert_card.dart';
import '../widgets/concert_filter_sheet.dart';

/// Halaman khusus daftar konser yang sedang Open Ticket (tab Explore).
class OpenTicketPage extends ConsumerStatefulWidget {
  const OpenTicketPage({super.key});

  @override
  ConsumerState<OpenTicketPage> createState() => _OpenTicketPageState();
}

class _OpenTicketPageState extends ConsumerState<OpenTicketPage> {
  final _search = TextEditingController();
  bool _isGrid = false;

  @override
  void initState() {
    super.initState();
    _search.text = ref.read(exploreFilterProvider).query;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openFilter() async {
    final current = ref.read(exploreFilterProvider);
    final updated = await showConcertFilterSheet(context, current);
    if (updated != null) {
      ref.read(exploreFilterProvider.notifier).set(updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final filter = ref.watch(exploreFilterProvider);
    final concertsAsync = ref.watch(concertListProvider(filter));

    // Sinkronkan controller bila query diubah dari luar (misal dari Home).
    if (_search.text != filter.query) {
      _search.value = TextEditingValue(
        text: filter.query,
        selection: TextSelection.collapsed(offset: filter.query.length),
      );
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.pagePadding,
                AppSizes.s16,
                AppSizes.pagePadding,
                AppSizes.s12,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          filter.openOnly ? 'Sedang Open Ticket' : 'Jelajahi Konser',
                          style: AppTextStyles.headlineMedium.copyWith(color: p.textPrimary),
                        ),
                        Gap.h4,
                        Text(
                          filter.openOnly
                              ? 'Konser yang tiketnya bisa langsung dibeli'
                              : 'Semua konser termasuk segera hadir & sold out',
                          style: AppTextStyles.bodySmall.copyWith(color: p.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  // Toggle Grid / List
                  PressableScale(
                    onTap: () => setState(() => _isGrid = !_isGrid),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: AppSizes.radius12,
                        border: Border.all(color: p.border),
                      ),
                      child: Icon(
                        _isGrid ? Icons.view_list_rounded : Icons.grid_view_rounded,
                        color: p.textPrimary,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Search bar + Tombol Filter
            Padding(
              padding: AppSizes.pageInsets,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _search,
                      onChanged: (v) => ref.read(exploreFilterProvider.notifier).setQuery(v),
                      style: AppTextStyles.bodyMedium.copyWith(color: p.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Cari konser, artis, atau kota...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: filter.query.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _search.clear();
                                  ref.read(exploreFilterProvider.notifier).setQuery('');
                                },
                                icon: const Icon(Icons.close_rounded, size: 18),
                              )
                            : null,
                        contentPadding: const EdgeInsets.symmetric(vertical: AppSizes.s12),
                      ),
                    ),
                  ),
                  Gap.w12,
                  PressableScale(
                    onTap: _openFilter,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            gradient: filter.activeCount > 0 ? AppColors.primaryGradient : null,
                            color: filter.activeCount > 0 ? null : p.surface,
                            borderRadius: AppSizes.radius16,
                            border: Border.all(
                              color: filter.activeCount > 0 ? AppColors.transparent : p.border,
                            ),
                          ),
                          child: Icon(
                            Icons.tune_rounded,
                            color: filter.activeCount > 0 ? AppColors.white : p.textPrimary,
                          ),
                        ),
                        if (filter.activeCount > 0)
                          Positioned(
                            top: -4,
                            right: -4,
                            child: Container(
                              width: 20,
                              height: 20,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                color: AppColors.accent,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${filter.activeCount}',
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: AppColors.darkBackground,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Gap.h12,

            // Baris filter cepat: Open Ticket toggle + Sort chips
            SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: AppSizes.pageInsets,
                children: [
                  _QuickChip(
                    label: 'Open Ticket Saja',
                    icon: Icons.confirmation_number_rounded,
                    selected: filter.openOnly,
                    accent: AppColors.success,
                    onTap: () =>
                        ref.read(exploreFilterProvider.notifier).setOpenOnly(!filter.openOnly),
                  ),
                  Gap.w8,
                  for (final s in ConcertSort.values) ...[
                    _QuickChip(
                      label: s.label,
                      selected: filter.sort == s,
                      onTap: () => ref.read(exploreFilterProvider.notifier).setSort(s),
                    ),
                    Gap.w8,
                  ],
                ],
              ),
            ),
            Gap.h12,

            // Konten list / grid konser
            Expanded(
              child: RefreshIndicator(
                color: AppColors.secondary,
                onRefresh: () async {
                  ref.invalidate(concertListProvider(filter));
                  await ref.read(concertListProvider(filter).future);
                },
                child: concertsAsync.when(
                  loading: () => _isGrid ? const _GridShimmer() : const ShimmerList(count: 4),
                  error: (e, _) => ErrorState(
                    message: e.toString(),
                    onRetry: () => ref.invalidate(concertListProvider(filter)),
                  ),
                  data: (concerts) {
                    if (concerts.isEmpty) {
                      return ListView(
                        children: [
                          EmptyState(
                            icon: Icons.search_off_rounded,
                            title: 'Konser tidak ditemukan',
                            message:
                                'Coba ubah kata kunci pencarian atau reset filter untuk melihat konser lainnya.',
                            actionLabel: 'Reset Filter',
                            onAction: () {
                              _search.clear();
                              ref
                                  .read(exploreFilterProvider.notifier)
                                  .set(const ConcertFilter(openOnly: false));
                            },
                          ),
                        ],
                      );
                    }

                    if (_isGrid) {
                      return GridView.builder(
                        padding: const EdgeInsets.fromLTRB(
                          AppSizes.pagePadding,
                          AppSizes.s4,
                          AppSizes.pagePadding,
                          110,
                        ),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: AppSizes.s12,
                          mainAxisSpacing: AppSizes.s12,
                          mainAxisExtent: 266,
                        ),
                        itemCount: concerts.length,
                        itemBuilder: (_, i) {
                          final c = concerts[i];
                          return ConcertCard(
                            concert: c,
                            heroPrefix: 'explore_grid',
                            onTap: () => context.push(RoutePaths.concert(c.routeKey)),
                          );
                        },
                      );
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSizes.pagePadding,
                        AppSizes.s4,
                        AppSizes.pagePadding,
                        110,
                      ),
                      itemCount: concerts.length,
                      separatorBuilder: (_, _) => Gap.h12,
                      itemBuilder: (_, i) {
                        final c = concerts[i];
                        return ConcertListTile(
                          concert: c,
                          heroPrefix: 'explore_list',
                          onTap: () => context.push(RoutePaths.concert(c.routeKey)),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  const _QuickChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.accent,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final activeColor = accent ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppSizes.fast,
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.s12),
        decoration: BoxDecoration(
          color: selected ? activeColor.withValues(alpha: 0.18) : p.surface,
          borderRadius: AppSizes.radiusFull,
          border: Border.all(color: selected ? activeColor : p.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: selected ? activeColor : p.textSecondary),
              Gap.w4,
            ],
            Text(
              label,
              style: AppTextStyles.labelSmall.copyWith(
                color: selected ? activeColor : p.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GridShimmer extends StatelessWidget {
  const _GridShimmer();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(AppSizes.pagePadding),
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppSizes.s12,
        mainAxisSpacing: AppSizes.s12,
        mainAxisExtent: 266,
      ),
      itemCount: 6,
      itemBuilder: (_, _) => const ShimmerBox(borderRadius: AppSizes.radius20),
    );
  }
}
