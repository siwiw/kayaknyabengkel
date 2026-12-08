import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error/error_message.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/info_card.dart';
import '../../../shared/widgets/status_badge.dart';
import '../domain/booking.dart';
import 'booking_format.dart';
import 'booking_providers.dart';
import 'booking_status_ui.dart';

/// Tab Booking pelanggan: daftar booking saya (E12).
class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  Widget _item(BuildContext context, Booking b) {
    return InfoCard(
      onTap: () => context.push('/pelanggan/detail-booking/${b.id}'),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  b.code,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${b.serviceType?.name ?? 'Servis'} - '
                  '${b.vehicle?.brandModel ?? b.vehicle?.plateNumber ?? ''}',
                ),
                Text(
                  bookingWhenLabel(b.slot),
                  style: const TextStyle(color: AppColors.textMuted),
                ),
                const SizedBox(height: 10),
                StatusBadge(label: b.status.label, color: b.status.color),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.textMuted),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(myBookingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Booking Saya')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/pelanggan/baru-booking'),
        icon: const Icon(Icons.add),
        label: const Text('Booking Baru'),
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ErrorView(
              message: errorMessage(e),
              onRetry: () => ref.invalidate(myBookingsProvider),
            ),
          ),
        ),
        data: (list) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(myBookingsProvider);
            await ref.read(myBookingsProvider.future);
          },
          child: list.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    SizedBox(height: 120),
                    Center(
                      child: Text(
                        'Belum ada booking.',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    ),
                  ],
                )
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) => _item(context, list[i]),
                ),
        ),
      ),
    );
  }
}