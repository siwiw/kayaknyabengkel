import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/error/error_message.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/info_card.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/widgets/status_timeline.dart';
import '../domain/booking.dart';
import '../domain/booking_status.dart';
import 'booking_format.dart';
import 'booking_providers.dart';
import 'booking_status_ui.dart';

/// Layar 4: Detail status booking. Data dari repository (sementara: mock).
class BookingDetailScreen extends ConsumerWidget {
  const BookingDetailScreen({super.key, required this.bookingId});

  final int bookingId;

  Future<void> _confirmCancel(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Batalkan booking?'),
        content: const Text('Slot akan dibuka kembali untuk pelanggan lain.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Tidak'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Ya, batalkan',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    if (ok == true) {
      ref.read(cancelBookingProvider.notifier).cancel(bookingId);
    }
  }

  Widget _content(Booking b, WidgetRef ref) {
    final dateFormat = DateFormat('EEEE, d MMM yyyy', 'id_ID');
    final slot = b.slot;
    final title =
        '${b.serviceType?.name ?? 'Servis'} - ${b.vehicle?.brandModel ?? b.vehicle?.plateNumber ?? ''}';

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(bookingDetailProvider(bookingId));
        await ref.read(bookingDetailProvider(bookingId).future);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              b.code,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 16),
          InfoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  slot == null
                      ? '-'
                      : '${dateFormat.format(slot.slotDate)} • ${slot.startLabel}',
                ),
                if (b.customerNote != null && b.customerNote!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Keluhan: ${b.customerNote}',
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                ],
                const SizedBox(height: 12),
                StatusBadge(label: b.status.label, color: b.status.color),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Row(
            children: [
              Icon(Icons.check_circle_outline, size: 24),
              SizedBox(width: 10),
              Text(
                'Status Pengerjaan',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: StatusTimeline(steps: buildTimelineSteps(b)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AsyncValue<Booking?>>(cancelBookingProvider, (previous, next) {
      if (next.isLoading) return;
      final error = next.error;
      final messenger = ScaffoldMessenger.of(context);
      if (error != null) {
        messenger.showSnackBar(SnackBar(content: Text(errorMessage(error))));
        ref.read(cancelBookingProvider.notifier).reset();
      } else if (next.value != null) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Booking dibatalkan.')),
        );
        ref.read(cancelBookingProvider.notifier).reset();
      }
    });

    final async = ref.watch(bookingDetailProvider(bookingId));
    final booking = async.value;
    final cancelling = ref.watch(cancelBookingProvider).isLoading;

    Widget? bottom;
    if (booking != null) {
      final label = booking.status == BookingStatus.dibatalkan
          ? 'Booking dibatalkan'
          : booking.status.canCustomerCancel
              ? 'Batalkan Booking'
              : 'Batalkan Booking (nonaktif)';
      final enabled = booking.status.canCustomerCancel && !cancelling;

      bottom = SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton(
            onPressed: enabled ? () => _confirmCancel(context, ref) : null,
            child: cancelling
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(label),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Booking Servis')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ErrorView(
              message: errorMessage(e),
              onRetry: () => ref.invalidate(bookingDetailProvider(bookingId)),
            ),
          ),
        ),
        data: (b) => _content(b, ref),
      ),
      bottomNavigationBar: bottom,
    );
  }
}