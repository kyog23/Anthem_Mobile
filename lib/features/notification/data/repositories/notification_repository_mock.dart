import '../../../../core/config/env.dart';
import '../../../../mock/mock_database.dart';
import '../../domain/repositories/notification_repository.dart';
import '../models/notification_model.dart';

class NotificationRepositoryMock implements NotificationRepository {
  NotificationRepositoryMock([MockDatabase? db]) : _db = db ?? MockDatabase.instance;

  final MockDatabase _db;

  @override
  Future<List<NotificationModel>> getNotifications() async {
    await Future<void>.delayed(Env.mockDelay);
    return [..._db.notifications];
  }

  @override
  Future<void> markAllAsRead() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    _db.notifications = _db.notifications.map((n) => n.copyWith(isRead: true)).toList();
  }
}
