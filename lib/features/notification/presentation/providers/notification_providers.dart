import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/env.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/models/notification_model.dart';
import '../../data/repositories/notification_repository_impl.dart';
import '../../data/repositories/notification_repository_mock.dart';
import '../../domain/repositories/notification_repository.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return Env.useMock
      ? NotificationRepositoryMock()
      : NotificationRepositoryImpl(ref.watch(dioClientProvider));
});

final notificationsProvider =
    AsyncNotifierProvider<NotificationsNotifier, List<NotificationModel>>(NotificationsNotifier.new);

class NotificationsNotifier extends AsyncNotifier<List<NotificationModel>> {
  @override
  Future<List<NotificationModel>> build() =>
      ref.watch(notificationRepositoryProvider).getNotifications();

  Future<void> markAllAsRead() async {
    final current = state.value ?? [];
    state = AsyncData(current.map((n) => n.copyWith(isRead: true)).toList());
    await ref.read(notificationRepositoryProvider).markAllAsRead();
  }

  void markAsRead(String id) {
    final current = state.value ?? [];
    state = AsyncData([
      for (final n in current) n.id == id ? n.copyWith(isRead: true) : n,
    ]);
  }
}

final unreadNotificationCountProvider = Provider<int>((ref) {
  final list = ref.watch(notificationsProvider).value ?? [];
  return list.where((n) => !n.isRead).length;
});
