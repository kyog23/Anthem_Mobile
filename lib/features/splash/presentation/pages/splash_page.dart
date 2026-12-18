import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/gradient_background.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> with TickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..forward();

  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);

  late final Animation<double> _logoScale = Tween(begin: 0.68, end: 1.0).animate(
    CurvedAnimation(parent: _intro, curve: const Interval(0.0, 0.42, curve: Curves.easeOutBack)),
  );
  late final Animation<double> _logoFade = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0.0, 0.30, curve: Curves.easeOut),
  );
  late final Animation<double> _logoTilt = Tween(begin: -0.08, end: 0.0).animate(
    CurvedAnimation(parent: _intro, curve: const Interval(0.0, 0.45, curve: Curves.easeOutCubic)),
  );

  late final Animation<double> _brandFade = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0.24, 0.58, curve: Curves.easeOut),
  );
  late final Animation<Offset> _brandSlide = Tween(
    begin: const Offset(0, 0.28),
    end: Offset.zero,
  ).animate(
    CurvedAnimation(parent: _intro, curve: const Interval(0.24, 0.58, curve: Curves.easeOutCubic)),
  );

  late final Animation<double> _metaFade = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0.42, 0.76, curve: Curves.easeOut),
  );
  late final Animation<double> _progress = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0.15, 0.96, curve: Curves.easeInOutCubic),
  );

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await Future.wait([
      ref.read(authProvider.notifier).restoreSession(),
      Future<void>.delayed(const Duration(milliseconds: 2300)),
    ]);
    if (!mounted) return;
    final auth = ref.read(authProvider);
    if (auth.isAuthenticated) {
      context.go(RoutePaths.home);
    } else {
      context.go(RoutePaths.login);
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      body: GradientBackground(
        intensity: 1.15,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.s24),
            child: Column(
              children: [
                const Spacer(flex: 3),

                // Emblem tiket + halo neon berdenyut halus
                SizedBox(
                  width: 196,
                  height: 196,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AnimatedBuilder(
                        animation: _pulse,
                        builder: (_, _) {
                          final v = _pulse.value;
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 176 + (v * 14),
                                height: 176 + (v * 14),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.primary.withValues(alpha: 0.16 - v * 0.08),
                                    width: 1.2,
                                  ),
                                ),
                              ),
                              Container(
                                width: 140 + (v * 8),
                                height: 140 + (v * 8),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      AppColors.primary.withValues(alpha: 0.24),
                                      AppColors.secondary.withValues(alpha: 0.10),
                                      AppColors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      FadeTransition(
                        opacity: _logoFade,
                        child: ScaleTransition(
                          scale: _logoScale,
                          child: AnimatedBuilder(
                            animation: _logoTilt,
                            builder: (_, child) => Transform.rotate(
                              angle: _logoTilt.value,
                              child: child,
                            ),
                            child: const AppLogo(size: 100, showText: false),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Gap.h24,

                // Wordmark dual-tone Aftertix
                FadeTransition(
                  opacity: _brandFade,
                  child: SlideTransition(
                    position: _brandSlide,
                    child: const AppLogo(showIcon: false, textSize: 38),
                  ),
                ),

                Gap.h12,

                // Badge & tagline
                FadeTransition(
                  opacity: _metaFade,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.s12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.14),
                          borderRadius: AppSizes.radiusFull,
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.confirmation_number_outlined,
                              size: 13,
                              color: AppColors.accent,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'OFFICIAL CONCERT TICKETING',
                              style: AppTextStyles.labelSmall.copyWith(
                                color: AppColors.accent,
                                fontSize: 10,
                                letterSpacing: 1.1,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Gap.h12,
                      Text(
                        'Tiket Konser Resmi, Cepat & Aman',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: p.textSecondary,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(flex: 3),

                // Progress bar gradient minimalis + versi
                FadeTransition(
                  opacity: _metaFade,
                  child: Column(
                    children: [
                      SizedBox(
                        width: 148,
                        height: 4,
                        child: ClipRRect(
                          borderRadius: AppSizes.radiusFull,
                          child: ColoredBox(
                            color: p.border.withValues(alpha: 0.65),
                            child: AnimatedBuilder(
                              animation: _progress,
                              builder: (_, _) => FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: _progress.value.clamp(0.06, 1.0),
                                child: const DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: AppColors.primaryGradient,
                                    borderRadius: AppSizes.radiusFull,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Gap.h16,
                      Text(
                        'Aftertix • v1.0.0',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: p.textMuted,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ],
                  ),
                ),
                Gap.h32,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
