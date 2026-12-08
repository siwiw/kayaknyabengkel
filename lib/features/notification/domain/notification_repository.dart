import 'app_notification.dart';

abstract class NotificationRepository {
  /// GET /notifications (endpoint masih diminta ke backend).
  /// Terbaru di atas.
  Future<List<AppNotification>> getNotifications();

  /// PATCH /notifications/{id}/read (masih diminta ke backend).
  /// Melempar AppException notFound (404) bila tidak ada.
  Future<void> markRead(int id);

  /// Menandai semua notifikasi sebagai sudah dibaca.
  Future<void> markAllRead();
}