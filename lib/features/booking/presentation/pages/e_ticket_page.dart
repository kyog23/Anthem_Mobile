import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/snackbar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/gradient_background.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../providers/booking_providers.dart';
import '../widgets/e_ticket_card.dart';

class ETicketPage extends ConsumerStatefulWidget {
  const ETicketPage({super.key, required this.bookingId});

  final String bookingId;

  @override
  ConsumerState<ETicketPage> createState() => _ETicketPageState();
}

class _ETicketPageState extends ConsumerState<ETicketPage> {
  final _pageController = PageController(viewportFraction: 0.9);
  int _index = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final bookingAsync = ref.watch(bookingDetailProvider(widget.bookingId));

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('E-Ticket'),
        leading: Center(
          child: AppIconButton(
            icon: Icons.arrow_back_rounded,
            size: 40,
            onTap: () => context.canPop() ? context.pop() : context.go(RoutePaths.bookings),
          ),
        ),
      ),
      body: GradientBackground(
        intensity: 0.9,
        child: SafeArea(
          child: bookingAsync.when(
            loading: () => const ShimmerList(count: 1, itemHeight: 480),
            error: (e, _) => ErrorState(
              message: e.toString(),
              onRetry: () => ref.invalidate(bookingDetailProvider(widget.bookingId)),
            ),
            data: (booking) {
              final count = booking.items.length;
              return Column(
                children: [
                  if (count > 1) ...[
                    Gap.h8,
                    Text(
                      'Tiket ${_index + 1} dari $count  •  Geser untuk tiket lainnya',
                      style: AppTextStyles.labelSmall.copyWith(color: p.textSecondary),
                    ),
                    Gap.h8,
                  ],
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: count,
                      onPageChanged: (i) => setState(() => _index = i),
                      itemBuilder: (_, i) => SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.s6,
                          vertical: AppSizes.s8,
                        ),
                        child: ETicketCard(
                          booking: booking,
                          item: booking.items[i],
                          ticketNumber: i + 1,
                        ),
                      ),
                    ),
                  ),
                  if (count > 1) ...[
                    Gap.h8,
                    SmoothPageIndicator(
                      controller: _pageController,
                      count: count,
                      effect: ExpandingDotsEffect(
                        dotHeight: 7,
                        dotWidth: 7,
                        expansionFactor: 3.5,
                        activeDotColor: AppColors.secondary,
                        dotColor: p.border,
                      ),
                    ),
                  ],
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSizes.pagePadding,
                      AppSizes.s16,
                      AppSizes.pagePadding,
                      AppSizes.s16,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: AppButton.outline(
                            label: 'Bagikan',
                            icon: Icons.share_rounded,
                            onPressed: () => showAppSnackBar(
                              context,
                              'E-ticket ${booking.bookingCode} siap dibagikan 📤',
                              type: SnackType.info,
                            ),
                          ),
                        ),
                        Gap.w12,
                        Expanded(
                          child: AppButton(
                            label: 'Simpan Galeri',
                            icon: Icons.download_rounded,
                            onPressed: () => showAppSnackBar(
                              context,
                              'E-ticket berhasil disimpan ke galeri ✅',
                              type: SnackType.success,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
