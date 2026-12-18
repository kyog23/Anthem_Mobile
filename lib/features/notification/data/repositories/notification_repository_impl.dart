import '../../../../core/network/dio_client.dart';
import '../../domain/repositories/notification_repository.dart';
import '../models/notification_model.dart';

/// Backend Aftertix saat ini belum menyediakan endpoint notifikasi khusus.
/// Mengembalikan list kosong secara aman agar UI tidak error 404.
class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl(this._client);

  // Disiapkan ketika endpoint `/api/notifications` tersedia di backend.
  // ignore: unused_field
  final DioClient _client;

  @override
  Future<List<NotificationModel>> getNotifications() async => const [];

  @override
  Future<void> markAllAsRead() async {}
}
