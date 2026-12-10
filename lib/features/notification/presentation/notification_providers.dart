import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/repository_providers.dart';
import '../../../core/network/auto_refresh.dart'; 
import '../domain/app_notification.dart';

/// Daftar notifikasi pelanggan, terbaru di atas.
final notificationsProvider = FutureProvider.autoDispose<List<AppNotification>>(
  (ref) { autoRefresh(ref); return ref.watch(notificationRepositoryProvider).getNotifications(); },
);

/// Status aksi menandai dibaca. Error = AppException.
class NotificationActionNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> markRead(int id) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard<void>(
      () => ref.read(notificationRepositoryProvider).markRead(id),
    );
    ref.invalidate(notificationsProvider);
  }

  Future<void> markAllRead() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard<void>(
      () => ref.read(notificationRepositoryProvider).markAllRead(),
    );
    ref.invalidate(notificationsProvider);
  }

  void reset() => state = const AsyncData(null);
}

final notificationActionProvider =
    AsyncNotifierProvider<NotificationActionNotifier, void>(
  NotificationActionNotifier.new,
);