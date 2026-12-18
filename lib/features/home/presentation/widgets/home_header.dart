import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../notification/presentation/providers/notification_providers.dart';

class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final user = ref.watch(authProvider).user;
    final unread = ref.watch(unreadNotificationCountProvider);

    return Padding(
      padding: AppSizes.pageInsets,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top App Bar: Brand Logo Aftertix + Notifikasi & Avatar
          Row(
            children: [
              const AppLogo(size: 34, textSize: 20),
              const Spacer(),
              AppIconButton(
                icon: Icons.notifications_none_rounded,
                size: 42,
                badge: unread > 0,
                onTap: () => context.push(RoutePaths.notifications),
              ),
              Gap.w12,
              GestureDetector(
                onTap: () => context.go(RoutePaths.profile),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    shape: BoxShape.circle,
                  ),
                  child: ClipOval(
                    child: user?.avatarUrl != null
                        ? AppNetworkImage(url: user!.avatarUrl!, width: 38, height: 38)
                        : Container(
                            width: 38,
                            height: 38,
                            color: p.surfaceAlt,
                            alignment: Alignment.center,
                            child: Text(
                              user?.initials ?? 'A',
                              style: AppTextStyles.titleSmall.copyWith(color: AppColors.white),
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
          Gap.h20,

          // Greeting + Lokasi
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hai, ${user?.firstName ?? 'Teman Konser'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.headlineSmall.copyWith(
                        color: p.textPrimary,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Temukan konser favoritmu & amankan tiket resmi.',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall.copyWith(color: p.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
