import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/snackbar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../data/models/notification_model.dart';
import '../providers/notification_providers.dart';

class NotificationPage extends ConsumerWidget {
  const NotificationPage({super.key});

  static (IconData, Color) _styleOf(NotificationType t) => switch (t) {
        NotificationType.promo => (Icons.local_offer_rounded, AppColors.secondary),
        NotificationType.payment => (Icons.payments_rounded, AppColors.success),
        NotificationType.reminder => (Icons.alarm_rounded, AppColors.accent),
        NotificationType.info => (Icons.notifications_rounded, AppColors.primary),
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final asyncNotifs = ref.watch(notificationsProvider);
    final unread = ref.watch(unreadNotificationCountProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi'),
        leading: Center(
          child: AppIconButton(
            icon: Icons.arrow_back_rounded,
            size: 40,
            onTap: () => context.pop(),
          ),
        ),
        actions: [
          if (unread > 0)
            TextButton(
              onPressed: () async {
                await ref.read(notificationsProvider.notifier).markAllAsRead();
                if (context.mounted) {
                  showAppSnackBar(context, 'Semua notifikasi ditandai sudah dibaca');
                }
              },
              child: Text(
                'Tandai Dibaca',
                style: AppTextStyles.labelMedium.copyWith(color: AppColors.secondary),
              ),
            ),
          Gap.w8,
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.secondary,
        onRefresh: () async {
          ref.invalidate(notificationsProvider);
          await ref.read(notificationsProvider.future);
        },
        child: asyncNotifs.when(
          loading: () => const ShimmerList(count: 5, itemHeight: 92),
          error: (e, _) => ErrorState(
            message: e.toString(),
            onRetry: () => ref.invalidate(notificationsProvider),
          ),
          data: (list) {
            if (list.isEmpty) {
              return ListView(
                children: const [
                  EmptyState(
                    icon: Icons.notifications_off_outlined,
                    title: 'Belum ada notifikasi',
                    message: 'Info promo, pembayaran, dan pengingat konsermu akan muncul di sini.',
                  ),
                ],
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(AppSizes.pagePadding),
              itemCount: list.length,
              separatorBuilder: (_, _) => Gap.h12,
              itemBuilder: (_, i) {
                final n = list[i];
                final (icon, color) = _styleOf(n.type);
                return GestureDetector(
                  onTap: () => ref.read(notificationsProvider.notifier).markAsRead(n.id),
                  child: AnimatedContainer(
                    duration: AppSizes.normal,
                    padding: const EdgeInsets.all(AppSizes.s16),
                    decoration: BoxDecoration(
                      color: n.isRead ? p.surface : color.withValues(alpha: 0.08),
                      borderRadius: AppSizes.radius20,
                      border: Border.all(
                        color: n.isRead ? p.border : color.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.16),
                            borderRadius: AppSizes.radius12,
                          ),
                          child: Icon(icon, color: color, size: 22),
                        ),
                        Gap.w12,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      n.title,
                                      style: AppTextStyles.titleSmall.copyWith(
                                        color: p.textPrimary,
                                      ),
                                    ),
                                  ),
                                  if (!n.isRead)
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: color,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                              Gap.h4,
                              Text(
                                n.body,
                                style: AppTextStyles.bodySmall.copyWith(color: p.textSecondary),
                              ),
                              Gap.h8,
                              Text(
                                DateFormatter.relative(n.createdAt),
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: p.textMuted,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
