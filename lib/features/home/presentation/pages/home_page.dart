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
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../../concert/data/models/concert_model.dart';
import '../../../concert/domain/entities/concert_filter.dart';
import '../../../concert/presentation/providers/concert_providers.dart';
import '../../../concert/presentation/widgets/concert_card.dart';
import '../widgets/coming_soon_card.dart';
import '../widgets/hero_carousel.dart';
import '../widgets/home_header.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final concertsAsync = ref.watch(allConcertsProvider);
    final categories = ref.watch(eventCategoriesProvider).value ?? const ['Semua'];
    final selectedGenre = ref.watch(homeGenreProvider);

    void openExplore({bool openOnly = true, String? genre}) {
      ref.read(exploreFilterProvider.notifier).set(
            ConcertFilter(openOnly: openOnly, genre: genre),
          );
      context.go(RoutePaths.explore);
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.secondary,
          onRefresh: () async {
            ref.invalidate(allConcertsProvider);
            ref.invalidate(eventCategoriesProvider);
            ref.invalidate(eventCitiesProvider);
            await ref.read(allConcertsProvider.future);
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Gap.h16,
                    const HomeHeader(),
                    Gap.h16,

                    // Search Bar (tap menuju Explore)
                    Padding(
                      padding: AppSizes.pageInsets,
                      child: PressableScale(
                        onTap: () => openExplore(openOnly: false),
                        child: Container(
                          height: 50,
                          padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
                          decoration: BoxDecoration(
                            color: p.surface,
                            borderRadius: const BorderRadius.all(Radius.circular(14)),
                            border: Border.all(color: p.border),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.search_rounded, color: p.textMuted, size: 21),
                              Gap.w12,
                              Expanded(
                                child: Text(
                                  'Cari konser, artis, atau kota...',
                                  style: AppTextStyles.bodyMedium.copyWith(color: p.textMuted),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.14),
                                  borderRadius: const BorderRadius.all(Radius.circular(10)),
                                ),
                                child: const Icon(
                                  Icons.tune_rounded,
                                  size: 17,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Gap.h20,
                  ],
                ),
              ),

              // Konten Utama
              concertsAsync.when(
                loading: () => const SliverToBoxAdapter(child: _HomeShimmer()),
                error: (e, _) => SliverFillRemaining(
                  child: ErrorState(
                    message: e.toString(),
                    onRetry: () => ref.invalidate(allConcertsProvider),
                  ),
                ),
                data: (concerts) {
                  if (concerts.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: EmptyState(
                        icon: Icons.confirmation_number_outlined,
                        title: 'Belum ada konser tersedia',
                        message:
                            'Saat ini belum ada event yang dipublikasikan. Tarik ke bawah untuk memuat ulang katalog konser.',
                        actionLabel: 'Muat Ulang',
                        onAction: () => ref.invalidate(allConcertsProvider),
                      ),
                    );
                  }

                  final featured = concerts.where((c) => c.isFeatured).toList();
                  final filtered = selectedGenre == null
                      ? concerts
                      : concerts.where((c) => c.genre == selectedGenre).toList();
                  final openList = filtered.where((c) => c.status.canBuy).toList();
                  final comingSoon =
                      concerts.where((c) => c.status == ConcertStatus.comingSoon).toList();
                  final recommended = [...filtered]
                    ..sort((a, b) => b.popularity.compareTo(a.popularity));

                  return SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Hero Carousel
                        HeroCarousel(
                          concerts: featured.isEmpty ? concerts.take(3).toList() : featured,
                          onTap: (c) => context.push(RoutePaths.concert(c.routeKey)),
                        ),
                        Gap.h24,

                        // Chip Kategori / Genre
                        if (categories.length > 1) ...[
                          SizedBox(
                            height: 38,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              padding: AppSizes.pageInsets,
                              itemCount: categories.length,
                              separatorBuilder: (_, _) => Gap.w8,
                              itemBuilder: (_, i) {
                                final g = categories[i];
                                final isSelected =
                                    (g == 'Semua' && selectedGenre == null) || g == selectedGenre;
                                return GestureDetector(
                                  onTap: () => ref
                                      .read(homeGenreProvider.notifier)
                                      .select(g == 'Semua' ? null : g),
                                  child: AnimatedContainer(
                                    duration: AppSizes.fast,
                                    padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      gradient: isSelected ? AppColors.primaryGradient : null,
                                      color: isSelected ? null : p.surface,
                                      borderRadius: AppSizes.radiusFull,
                                      border: Border.all(
                                        color: isSelected ? AppColors.transparent : p.border,
                                      ),
                                    ),
                                    child: Text(
                                      g,
                                      style: AppTextStyles.labelMedium.copyWith(
                                        color: isSelected ? AppColors.white : p.textSecondary,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          Gap.h24,
                        ],

                        // Section: Sedang Open Ticket
                        SectionHeader(
                          title: 'Sedang Open Ticket',
                          subtitle: 'Amankan tiketmu sebelum kehabisan',
                          leadingIcon: Icons.local_fire_department_rounded,
                          iconColor: AppColors.secondary,
                          onAction: () => openExplore(openOnly: true, genre: selectedGenre),
                        ),
                        Gap.h16,
                        if (openList.isEmpty)
                          Padding(
                            padding: AppSizes.pageInsets,
                            child: Text(
                              'Belum ada konser open ticket untuk kategori ini.',
                              style: AppTextStyles.bodyMedium.copyWith(color: p.textSecondary),
                            ),
                          )
                        else
                          SizedBox(
                            height: 304,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              padding: AppSizes.pageInsets,
                              itemCount: openList.length,
                              separatorBuilder: (_, _) => Gap.w16,
                              itemBuilder: (_, i) {
                                final c = openList[i];
                                return ConcertCard(
                                  concert: c,
                                  width: 236,
                                  heroPrefix: 'home_open',
                                  onTap: () => context.push(RoutePaths.concert(c.routeKey)),
                                );
                              },
                            ),
                          ),
                        Gap.h24,

                        // Section: Segera Hadir
                        if (comingSoon.isNotEmpty) ...[
                          SectionHeader(
                            title: 'Segera Hadir',
                            subtitle: 'Pasang pengingat sebelum war tiket',
                            leadingIcon: Icons.schedule_rounded,
                            iconColor: AppColors.accent,
                            onAction: () => openExplore(openOnly: false),
                          ),
                          Gap.h16,
                          SizedBox(
                            height: 138,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              padding: AppSizes.pageInsets,
                              itemCount: comingSoon.length,
                              separatorBuilder: (_, _) => Gap.w12,
                              itemBuilder: (_, i) {
                                final c = comingSoon[i];
                                return ComingSoonCard(
                                  concert: c,
                                  onTap: () => context.push(RoutePaths.concert(c.routeKey)),
                                );
                              },
                            ),
                          ),
                          Gap.h24,
                        ],

                        // Section: Rekomendasi
                        if (recommended.isNotEmpty) ...[
                          SectionHeader(
                            title: 'Rekomendasi Untukmu',
                            subtitle: 'Konser terpopuler pilihan penonton',
                            leadingIcon: Icons.auto_awesome_rounded,
                            iconColor: AppColors.primary,
                            onAction: () => openExplore(openOnly: false),
                          ),
                          Gap.h16,
                          Padding(
                            padding: AppSizes.pageInsets,
                            child: Column(
                              children: [
                                for (final c in recommended.take(4)) ...[
                                  ConcertListTile(
                                    concert: c,
                                    heroPrefix: 'home_rec',
                                    onTap: () => context.push(RoutePaths.concert(c.routeKey)),
                                  ),
                                  Gap.h12,
                                ],
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 110),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeShimmer extends StatelessWidget {
  const _HomeShimmer();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSizes.pageInsets,
      child: Column(
        children: const [
          ShimmerBox(height: 220, borderRadius: AppSizes.radius24),
          Gap.h24,
          ShimmerBox(height: 40, borderRadius: AppSizes.radiusFull),
          Gap.h24,
          ShimmerBox(height: 250, borderRadius: AppSizes.radius20),
          Gap.h24,
          ShimmerBox(height: 120, borderRadius: AppSizes.radius20),
        ],
      ),
    );
  }
}
