import 'dart:async';

import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../../concert/data/models/concert_model.dart';
import '../../../concert/presentation/widgets/concert_status_badge.dart';

/// Carousel konser unggulan di Home dengan auto-slide & page indicator.
class HeroCarousel extends StatefulWidget {
  const HeroCarousel({super.key, required this.concerts, required this.onTap});

  final List<ConcertModel> concerts;
  final ValueChanged<ConcertModel> onTap;

  @override
  State<HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<HeroCarousel> {
  final _controller = PageController(viewportFraction: 0.88);
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || widget.concerts.length < 2 || !_controller.hasClients) return;
      final next = (_index + 1) % widget.concerts.length;
      _controller.animateToPage(
        next,
        duration: AppSizes.slow,
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (widget.concerts.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        SizedBox(
          height: 228,
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.concerts.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (_, i) {
              final c = widget.concerts[i];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.s6),
                child: PressableScale(
                  onTap: () => widget.onTap(c),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: AppSizes.radius24,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.25),
                          blurRadius: 24,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Hero(
                          tag: 'concert_${c.id}',
                          child: AppNetworkImage(url: c.bannerUrl),
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(gradient: AppColors.posterOverlay),
                        ),
                        Positioned(
                          top: AppSizes.s16,
                          left: AppSizes.s16,
                          child: ConcertStatusBadge(status: c.status),
                        ),
                        Positioned(
                          left: AppSizes.s16,
                          right: AppSizes.s16,
                          bottom: AppSizes.s16,
                          child: GlassCard(
                            onDark: true,
                            borderRadius: AppSizes.radius16,
                            padding: const EdgeInsets.all(AppSizes.s12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        c.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.titleMedium.copyWith(
                                          color: AppColors.white,
                                        ),
                                      ),
                                      Gap.h4,
                                      Text(
                                        '${DateFormatter.short(c.startDate)} • ${c.city}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.bodySmall.copyWith(
                                          color: AppColors.white.withValues(alpha: 0.8),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Gap.w12,
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Mulai',
                                      style: AppTextStyles.labelSmall.copyWith(
                                        color: AppColors.accent,
                                        fontSize: 10,
                                      ),
                                    ),
                                    Text(
                                      CurrencyFormatter.rupiah(c.minPrice),
                                      style: AppTextStyles.titleSmall.copyWith(
                                        color: AppColors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Gap.h12,
        SmoothPageIndicator(
          controller: _controller,
          count: widget.concerts.length,
          effect: ExpandingDotsEffect(
            dotHeight: 7,
            dotWidth: 7,
            expansionFactor: 3.5,
            spacing: 6,
            activeDotColor: AppColors.secondary,
            dotColor: p.border,
          ),
        ),
      ],
    );
  }
}
