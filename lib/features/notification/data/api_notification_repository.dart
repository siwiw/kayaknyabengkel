import '../../../core/network/dio_client.dart';
import '../../../core/network/json_utils.dart';
import '../../../core/network/paging.dart';
import '../domain/app_notification.dart';
import '../domain/notification_repository.dart';

/// Notifikasi pelanggan lewat API Laravel.
class ApiNotificationRepository implements NotificationRepository {
  ApiNotificationRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<AppNotification>> getNotifications() async {
    final items = await getAllPages(_api, '/notifications');
    return [for (final j in items) AppNotification.fromJson(j)];
  }

  @override
  Future<void> markRead(int id) async {
    await _api.patch('/notifications/$id/read');
  }

  @override
  Future<void> markAllRead() async {
    // Server tidak punya endpoint "tandai semua": tandai satu per satu.
    final unread = await getAllPages(
      _api,
      '/notifications',
      query: {'unread': 1},
    );
    for (final n in unread) {
      await markRead(asInt(n['id']));
    }
  }
}