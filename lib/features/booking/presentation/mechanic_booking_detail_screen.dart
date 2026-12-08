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
import 'booking_format.dart';
import 'booking_status_ui.dart';
import 'staff_providers.dart';

/// Detail tugas untuk mekanik: data booking dan linimasa status.
/// Perubahan status dilakukan dari daftar Tugas.
class MechanicBookingDetailScreen extends ConsumerWidget {
  const MechanicBookingDetailScreen({super.key, required this.bookingId});

  final int bookingId;

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 96,
              child: Text(
                label,
                style: const TextStyle(color: AppColors.textMuted),
              ),
            ),
            Expanded(
              child: Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      );

  Widget _content(WidgetRef ref, Booking b) {
    final dateFormat = DateFormat('EEEE, d MMM yyyy', 'id_ID');
    final numFormat = NumberFormat.decimalPattern('id_ID');
    final vehicle = b.vehicle;
    final slot = b.slot;
    final km = vehicle?.currentKm;
    final note = b.customerNote;

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(staffBookingProvider(bookingId));
        await ref.read(staffBookingProvider(bookingId).future);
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
                _row('Kendaraan', vehicle?.brandModel ?? '-'),
                _row('Plat', vehicle?.plateNumber ?? '-'),
                if (km != null) _row('Kilometer', '${numFormat.format(km)} km'),
                _row('Servis', b.serviceType?.name ?? '-'),
                _row(
                  'Jadwal',
                  slot == null
                      ? '-'
                      : '${dateFormat.format(slot.slotDate)} • ${slot.startLabel}',
                ),
                if (note != null && note.isNotEmpty) _row('Keluhan', note),
                const SizedBox(height: 4),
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
    final async = ref.watch(staffBookingProvider(bookingId));

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Tugas')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ErrorView(
              message: errorMessage(e),
              onRetry: () => ref.invalidate(staffBookingProvider(bookingId)),
            ),
          ),
        ),
        data: (b) => _content(ref, b),
      ),
    );
  }
}