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
import '../../../../core/widgets/shimmer_box.dart';
import '../../data/models/booking_model.dart';
import '../providers/booking_providers.dart';
import '../widgets/booking_card.dart';

/// Halaman Booking Ticket / Tiket Saya (tab ke-3 di bottom nav).
class MyBookingsPage extends ConsumerStatefulWidget {
  const MyBookingsPage({super.key});

  @override
  ConsumerState<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends ConsumerState<MyBookingsPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 4, vsync: this);

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _handleTap(BookingModel booking) {
    switch (booking.status) {
      case BookingStatus.paid:
      case BookingStatus.used:
        context.push(RoutePaths.ticket(booking.id));
      case BookingStatus.pending:
        if (booking.paymentCode != null) {
          context.push(RoutePaths.waiting(booking.id));
        } else {
          context.push(RoutePaths.pay(booking.id));
        }
      case BookingStatus.expired:
      case BookingStatus.cancelled:
        context.push(RoutePaths.concert(booking.concert.routeKey));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final bookingsAsync = ref.watch(myBookingsProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.pagePadding,
                AppSizes.s16,
                AppSizes.pagePadding,
                AppSizes.s16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tiket Saya',
                    style: AppTextStyles.headlineMedium.copyWith(color: p.textPrimary),
                  ),
                  Gap.h4,
                  Text(
                    'Semua e-ticket dan riwayat pemesananmu',
                    style: AppTextStyles.bodySmall.copyWith(color: p.textSecondary),
                  ),
                ],
              ),
            ),

            // Custom Pill TabBar
            Padding(
              padding: AppSizes.pageInsets,
              child: Container(
                height: 44,
                padding: const EdgeInsets.all(AppSizes.s4),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: AppSizes.radiusFull,
                  border: Border.all(color: p.border),
                ),
                child: TabBar(
                  controller: _tabs,
                  isScrollable: false,
                  labelPadding: EdgeInsets.zero,
                  tabs: const [
                    Tab(text: 'Aktif'),
                    Tab(text: 'Menunggu'),
                    Tab(text: 'Selesai'),
                    Tab(text: 'Batal'),
                  ],
                ),
              ),
            ),
            Gap.h16,

            Expanded(
              child: bookingsAsync.when(
                loading: () => const ShimmerList(count: 3, itemHeight: 170),
                error: (e, _) => ErrorState(
                  message: e.toString(),
                  onRetry: () => ref.invalidate(myBookingsProvider),
                ),
                data: (all) {
                  final active = all.where((b) => b.status == BookingStatus.paid).toList();
                  final pending = all.where((b) => b.status == BookingStatus.pending).toList();
                  final done = all.where((b) => b.status == BookingStatus.used).toList();
                  final cancelled = all
                      .where(
                        (b) =>
                            b.status == BookingStatus.cancelled ||
                            b.status == BookingStatus.expired,
                      )
                      .toList();

                  return TabBarView(
                    controller: _tabs,
                    children: [
                      _BookingList(
                        items: active,
                        emptyTitle: 'Belum ada tiket aktif',
                        emptyMessage: 'Yuk cari konser favoritmu dan amankan tiketnya sekarang!',
                        showExplore: true,
                        onTap: _handleTap,
                        onRefresh: () async {
                          ref.invalidate(myBookingsProvider);
                          await ref.read(myBookingsProvider.future);
                        },
                      ),
                      _BookingList(
                        items: pending,
                        emptyTitle: 'Tidak ada tagihan',
                        emptyMessage: 'Semua pembayaranmu sudah beres.',
                        onTap: _handleTap,
                        onRefresh: () async {
                          ref.invalidate(myBookingsProvider);
                          await ref.read(myBookingsProvider.future);
                        },
                      ),
                      _BookingList(
                        items: done,
                        emptyTitle: 'Belum ada konser selesai',
                        emptyMessage: 'Tiket konser yang sudah kamu hadiri akan muncul di sini.',
                        onTap: _handleTap,
                        onRefresh: () async {
                          ref.invalidate(myBookingsProvider);
                          await ref.read(myBookingsProvider.future);
                        },
                      ),
                      _BookingList(
                        items: cancelled,
                        emptyTitle: 'Tidak ada pesanan batal',
                        emptyMessage: 'Pesanan yang dibatalkan atau kedaluwarsa tampil di sini.',
                        onTap: _handleTap,
                        onRefresh: () async {
                          ref.invalidate(myBookingsProvider);
                          await ref.read(myBookingsProvider.future);
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingList extends StatelessWidget {
  const _BookingList({
    required this.items,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.onTap,
    required this.onRefresh,
    this.showExplore = false,
  });

  final List<BookingModel> items;
  final String emptyTitle;
  final String emptyMessage;
  final ValueChanged<BookingModel> onTap;
  final Future<void> Function() onRefresh;
  final bool showExplore;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.secondary,
      onRefresh: onRefresh,
      child: items.isEmpty
          ? ListView(
              children: [
                EmptyState(
                  title: emptyTitle,
                  message: emptyMessage,
                  actionLabel: showExplore ? 'Jelajahi Konser' : null,
                  onAction: showExplore ? () => context.go(RoutePaths.explore) : null,
                ),
              ],
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.pagePadding,
                AppSizes.s4,
                AppSizes.pagePadding,
                110,
              ),
              itemCount: items.length,
              separatorBuilder: (_, _) => Gap.h16,
              itemBuilder: (_, i) => BookingCard(
                booking: items[i],
                onTap: () => onTap(items[i]),
              ),
            ),
    );
  }
}
