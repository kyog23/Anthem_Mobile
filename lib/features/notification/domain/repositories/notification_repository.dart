import '../../data/models/notification_model.dart';

abstract interface class NotificationRepository {
  Future<List<NotificationModel>> getNotifications();

  Future<void> markAllAsRead();
}
