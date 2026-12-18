import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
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
import '../../../../core/widgets/countdown_timer.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../data/models/concert_model.dart';
import '../providers/concert_providers.dart';
import '../widgets/concert_status_badge.dart';
import '../widgets/seat_map_card.dart';

class ConcertDetailPage extends ConsumerStatefulWidget {
  const ConcertDetailPage({super.key, required this.concertId});

  final String concertId;

  @override
  ConsumerState<ConcertDetailPage> createState() => _ConcertDetailPageState();
}

class _ConcertDetailPageState extends ConsumerState<ConcertDetailPage> {
  bool _bookmarked = false;
  bool _expandedDesc = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final asyncConcert = ref.watch(concertDetailProvider(widget.concertId));

    return Scaffold(
      body: asyncConcert.when(
        loading: () => const _DetailShimmer(),
        error: (e, _) => SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.s16),
                  child: AppIconButton(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => context.pop(),
                  ),
                ),
              ),
              Expanded(
                child: ErrorState(
                  message: e.toString(),
                  onRetry: () => ref.invalidate(concertDetailProvider(widget.concertId)),
                ),
              ),
            ],
          ),
        ),
        data: (concert) => Stack(
          children: [
            CustomScrollView(
              slivers: [
                // Parallax Poster AppBar
                SliverAppBar(
                  expandedHeight: 340,
                  pinned: true,
                  stretch: true,
                  backgroundColor: p.background,
                  leadingWidth: 68,
                  leading: Center(
                    child: AppIconButton(
                      icon: Icons.arrow_back_rounded,
                      glass: true,
                      onTap: () => context.canPop() ? context.pop() : context.go(RoutePaths.home),
                    ),
                  ),
                  actions: [
                    AppIconButton(
                      icon: _bookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                      glass: true,
                      onTap: () {
                        setState(() => _bookmarked = !_bookmarked);
                        showAppSnackBar(
                          context,
                          _bookmarked ? 'Disimpan ke favorit ❤️' : 'Dihapus dari favorit',
                        );
                      },
                    ),
                    Gap.w8,
                    AppIconButton(
                      icon: Icons.share_rounded,
                      glass: true,
                      onTap: () => showAppSnackBar(
                        context,
                        'Link konser "${concert.title}" disalin 🔗',
                        type: SnackType.success,
                      ),
                    ),
                    Gap.w16,
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    stretchModes: const [StretchMode.zoomBackground],
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        Hero(
                          tag: 'concert_${concert.id}',
                          child: AppNetworkImage(url: concert.bannerUrl),
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(gradient: AppColors.posterOverlay),
                        ),
                        Positioned(
                          left: AppSizes.pagePadding,
                          right: AppSizes.pagePadding,
                          bottom: AppSizes.s20,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  ConcertStatusBadge(status: concert.status),
                                  Gap.w8,
                                  GlassCard(
                                    onDark: true,
                                    borderRadius: AppSizes.radiusFull,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSizes.s12,
                                      vertical: AppSizes.s6,
                                    ),
                                    child: Text(
                                      concert.genre,
                                      style: AppTextStyles.labelSmall.copyWith(
                                        color: AppColors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Gap.h12,
                              Text(
                                concert.title,
                                style: AppTextStyles.headlineLarge.copyWith(color: AppColors.white),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Konten Detail
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSizes.pagePadding,
                      AppSizes.s20,
                      AppSizes.pagePadding,
                      120,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Banner Countdown jika Coming Soon
                        if (concert.status == ConcertStatus.comingSoon) ...[
                          _ComingSoonBanner(saleStart: concert.saleStart),
                          Gap.h20,
                        ],

                        // Info Tanggal, Waktu, Venue
                        AppCard(
                          child: Column(
                            children: [
                              _InfoRow(
                                icon: Icons.calendar_month_rounded,
                                iconColor: AppColors.primary,
                                title: DateFormatter.full(concert.startDate),
                                subtitle:
                                    '${DateFormatter.time(concert.startDate)} – ${DateFormatter.time(concert.endDate)} WIB',
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: AppSizes.s12),
                                child: Divider(),
                              ),
                              _InfoRow(
                                icon: Icons.location_on_rounded,
                                iconColor: AppColors.secondary,
                                title: '${concert.venue}, ${concert.city}',
                                subtitle: concert.address,
                              ),
                            ],
                          ),
                        ),
                        Gap.h24,

                        // Line-up Artis
                        if (concert.artists.isNotEmpty) ...[
                          Text(
                            'Line-up Artis',
                            style: AppTextStyles.titleLarge.copyWith(color: p.textPrimary),
                          ),
                          Gap.h12,
                          Wrap(
                            spacing: AppSizes.s8,
                            runSpacing: AppSizes.s8,
                            children: concert.artists
                                .map(
                                  (artist) => Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSizes.s12,
                                      vertical: AppSizes.s8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: p.surface,
                                      borderRadius: AppSizes.radiusFull,
                                      border: Border.all(color: p.border),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        CircleAvatar(
                                          radius: 12,
                                          backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                                          child: Text(
                                            artist.isNotEmpty ? artist[0].toUpperCase() : 'A',
                                            style: AppTextStyles.labelSmall.copyWith(
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ),
                                        Gap.w8,
                                        Text(
                                          artist,
                                          style: AppTextStyles.labelMedium.copyWith(
                                            color: p.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                          Gap.h24,
                        ],

                        // Deskripsi
                        Text(
                          'Tentang Konser',
                          style: AppTextStyles.titleLarge.copyWith(color: p.textPrimary),
                        ),
                        Gap.h8,
                        Text(
                          concert.description,
                          maxLines: _expandedDesc ? null : 3,
                          overflow: _expandedDesc ? null : TextOverflow.ellipsis,
                          style: AppTextStyles.bodyMedium.copyWith(color: p.textSecondary),
                        ),
                        GestureDetector(
                          onTap: () => setState(() => _expandedDesc = !_expandedDesc),
                          child: Padding(
                            padding: const EdgeInsets.only(top: AppSizes.s6),
                            child: Text(
                              _expandedDesc ? 'Tampilkan lebih sedikit' : 'Baca selengkapnya',
                              style: AppTextStyles.labelMedium.copyWith(color: AppColors.secondary),
                            ),
                          ),
                        ),
                        Gap.h24,

                        // Denah Venue (Seat Map)
                        Text(
                          'Denah Venue',
                          style: AppTextStyles.titleLarge.copyWith(color: p.textPrimary),
                        ),
                        Gap.h12,
                        SeatMapCard(categories: concert.ticketCategories),
                        Gap.h24,

                        // Daftar Kategori Tiket & Harga
                        Text(
                          'Kategori Tiket',
                          style: AppTextStyles.titleLarge.copyWith(color: p.textPrimary),
                        ),
                        Gap.h12,
                        for (final cat in concert.ticketCategories) ...[
                          Container(
                            margin: const EdgeInsets.only(bottom: AppSizes.s12),
                            padding: const EdgeInsets.all(AppSizes.s16),
                            decoration: BoxDecoration(
                              color: p.surface,
                              borderRadius: AppSizes.radius16,
                              border: Border.all(color: p.border),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            cat.name,
                                            style: AppTextStyles.titleMedium.copyWith(
                                              color: p.textPrimary,
                                            ),
                                          ),
                                          Gap.w8,
                                          if (cat.isSoldOut)
                                            Text(
                                              'HABIS',
                                              style: AppTextStyles.labelSmall.copyWith(
                                                color: AppColors.error,
                                              ),
                                            )
                                          else if (cat.isAlmostGone)
                                            Text(
                                              'Sisa ${cat.remaining}',
                                              style: AppTextStyles.labelSmall.copyWith(
                                                color: AppColors.warning,
                                              ),
                                            ),
                                        ],
                                      ),
                                      Gap.h4,
                                      Text(
                                        cat.description,
                                        style: AppTextStyles.bodySmall.copyWith(
                                          color: p.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Gap.w12,
                                Text(
                                  CurrencyFormatter.rupiah(cat.price),
                                  style: AppTextStyles.titleSmall.copyWith(
                                    color: cat.isSoldOut ? p.textMuted : AppColors.secondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        Gap.h12,

                        // Peta Lokasi (Preview)
                        Text(
                          'Lokasi Venue',
                          style: AppTextStyles.titleLarge.copyWith(color: p.textPrimary),
                        ),
                        Gap.h12,
                        ClipRRect(
                          borderRadius: AppSizes.radius20,
                          child: SizedBox(
                            height: 150,
                            width: double.infinity,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                const AppNetworkImage(url: AppAssets.venueMap),
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: AppColors.darkBackground.withValues(alpha: 0.55),
                                  ),
                                ),
                                Center(
                                  child: GlassCard(
                                    onDark: true,
                                    borderRadius: AppSizes.radiusFull,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSizes.s16,
                                      vertical: AppSizes.s12,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.location_on_rounded,
                                          color: AppColors.secondary,
                                          size: 20,
                                        ),
                                        Gap.w8,
                                        Text(
                                          '${concert.venue}, ${concert.city}',
                                          style: AppTextStyles.labelMedium.copyWith(
                                            color: AppColors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Gap.h24,

                        // Syarat & Ketentuan
                        AppCard(
                          padding: EdgeInsets.zero,
                          child: ExpansionTile(
                            shape: const RoundedRectangleBorder(borderRadius: AppSizes.radius20),
                            title: Text(
                              'Syarat & Ketentuan',
                              style: AppTextStyles.titleMedium.copyWith(color: p.textPrimary),
                            ),
                            childrenPadding: const EdgeInsets.fromLTRB(
                              AppSizes.s16,
                              0,
                              AppSizes.s16,
                              AppSizes.s16,
                            ),
                            children: [
                              for (var i = 0; i < concert.terms.length; i++)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: AppSizes.s8),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${i + 1}. ',
                                        style: AppTextStyles.bodySmall.copyWith(
                                          color: AppColors.accent,
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          concert.terms[i],
                                          style: AppTextStyles.bodySmall.copyWith(
                                            color: p.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Sticky Bottom CTA Bar
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.pagePadding,
                  AppSizes.s16,
                  AppSizes.pagePadding,
                  AppSizes.s16,
                ),
                decoration: BoxDecoration(
                  color: p.surface.withValues(alpha: 0.96),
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
                              'Harga mulai dari',
                              style: AppTextStyles.bodySmall.copyWith(color: p.textMuted),
                            ),
                            Text(
                              CurrencyFormatter.rupiah(concert.minPrice),
                              style: AppTextStyles.titleLarge.copyWith(color: AppColors.secondary),
                            ),
                          ],
                        ),
                      ),
                      Gap.w16,
                      Expanded(
                        child: AppButton(
                          label: switch (concert.status) {
                            ConcertStatus.open || ConcertStatus.sellingFast => 'Beli Tiket',
                            ConcertStatus.comingSoon => 'Ingatkan Saya',
                            ConcertStatus.soldOut => 'Sold Out',
                            ConcertStatus.closed => 'Ditutup',
                          },
                          onPressed: switch (concert.status) {
                            ConcertStatus.open || ConcertStatus.sellingFast => () =>
                                context.push(RoutePaths.buy(concert.routeKey)),
                            ConcertStatus.comingSoon => () => showAppSnackBar(
                                  context,
                                  'Pengingat aktif! Kami akan kabari saat penjualan dibuka 🔔',
                                  type: SnackType.success,
                                ),
                            _ => null,
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.14),
            borderRadius: AppSizes.radius12,
          ),
          child: Icon(icon, color: iconColor),
        ),
        Gap.w12,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.titleSmall.copyWith(color: p.textPrimary)),
              Gap.h4,
              Text(subtitle, style: AppTextStyles.bodySmall.copyWith(color: p.textSecondary)),
            ],
          ),
        ),
      ],
    );
  }
}

class _ComingSoonBanner extends StatelessWidget {
  const _ComingSoonBanner({required this.saleStart});

  final DateTime saleStart;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.s16),
      decoration: BoxDecoration(
        gradient: AppColors.accentGradient,
        borderRadius: AppSizes.radius20,
      ),
      child: CountdownBuilder(
        target: saleStart,
        builder: (_, d) {
          final days = d.inDays;
          final hours = d.inHours.remainder(24);
          final mins = d.inMinutes.remainder(60);
          final secs = d.inSeconds.remainder(60);
          return Row(
            children: [
              const Icon(Icons.timer_outlined, color: AppColors.white, size: 28),
              Gap.w12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Penjualan tiket dibuka dalam',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.white.withValues(alpha: 0.85),
                      ),
                    ),
                    Gap.h4,
                    Text(
                      '${days}h : ${hours}j : ${mins}m : ${secs}d',
                      style: AppTextStyles.titleLarge.copyWith(color: AppColors.white),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DetailShimmer extends StatelessWidget {
  const _DetailShimmer();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const ShimmerBox(height: 340, borderRadius: BorderRadius.zero),
          Padding(
            padding: const EdgeInsets.all(AppSizes.pagePadding),
            child: Column(
              children: const [
                ShimmerBox(height: 120),
                Gap.h16,
                ShimmerBox(height: 80),
                Gap.h16,
                ShimmerBox(height: 180),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
