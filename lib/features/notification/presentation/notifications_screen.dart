import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/error/error_message.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/info_card.dart';
import '../domain/app_notification.dart';
import 'notification_providers.dart';

/// Tab Notifikasi pelanggan (P4): daftar notifikasi dan tandai dibaca.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  static String _timeLabel(DateTime? t) {
    if (t == null) return '';
    final local = t.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(local.year, local.month, local.day);
    final hm = DateFormat('HH.mm').format(local);
    final diff = today.difference(day).inDays;

    if (diff == 0) return 'Hari ini $hm';
    if (diff == 1) return 'Kemarin $hm';
    return '${DateFormat('d MMM yyyy', 'id_ID').format(local)} • $hm';
  }

  static IconData _icon(String? type) => switch (type) {
        'reminder' || 'service_reminder' => Icons.alarm,
        'status' || 'booking_status' => Icons.build_circle_outlined,
        _ => Icons.notifications_outlined,
      };

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    AppNotification n,
  ) async {
    if (!n.isRead) {
      await ref.read(notificationActionProvider.notifier).markRead(n.id);
    }
    final bookingId = n.bookingId;
    if (bookingId != null && context.mounted) {
      context.push('/pelanggan/detail-booking/$bookingId');
    }
  }

  Widget _item(BuildContext context, WidgetRef ref, AppNotification n) {
    final unread = !n.isRead;

    return InfoCard(
      onTap: () => _open(context, ref, n),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.tint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_icon(n.type), color: AppColors.primaryDark),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        n.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ),
                    if (unread)
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(n.body),
                const SizedBox(height: 6),
                Text(
                  _timeLabel(n.sentAt),
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(
    BuildContext context,
    WidgetRef ref,
    List<AppNotification> list,
    bool busy,
  ) {
    final unread = list.where((n) => !n.isRead).length;

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(notificationsProvider);
        await ref.read(notificationsProvider.future);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          if (list.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 96),
              child: Center(
                child: Text(
                  'Belum ada notifikasi.',
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ),
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    unread > 0 ? '$unread belum dibaca' : 'Semua sudah dibaca',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: (unread > 0 && !busy)
                      ? () => ref
                          .read(notificationActionProvider.notifier)
                          .markAllRead()
                      : null,
                  child: const Text('Tandai semua dibaca'),
                ),
              ],
            ),
            const SizedBox(height: 4),
            for (final n in list) ...[
              _item(context, ref, n),
              const SizedBox(height: 12),
            ],
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AsyncValue<void>>(notificationActionProvider, (previous, next) {
      if (next.isLoading) return;
      final error = next.error;
      if (error != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(errorMessage(error))));
        ref.read(notificationActionProvider.notifier).reset();
      }
    });

    final async = ref.watch(notificationsProvider);
    final busy = ref.watch(notificationActionProvider).isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Notifikasi')),
      body: async.when(
        skipLoadingOnReload: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ErrorView(
              message: errorMessage(e),
              onRetry: () => ref.invalidate(notificationsProvider),
            ),
          ),
        ),
        data: (list) => _content(context, ref, list, busy),
      ),
    );
  }
}