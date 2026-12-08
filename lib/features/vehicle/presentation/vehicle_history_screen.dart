import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/error/error_message.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/info_card.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../booking/presentation/booking_providers.dart';
import '../domain/service_history.dart';
import '../domain/service_reminder.dart';
import '../domain/vehicle.dart';
import 'history_providers.dart';
import 'reminder_ui.dart';

/// Layar 5: Riwayat servis satu kendaraan dan jadwal servis berikutnya (E16).
class VehicleHistoryScreen extends ConsumerWidget {
  const VehicleHistoryScreen({super.key, required this.vehicleId});

  final int vehicleId;

  Widget _vehicleHeader(Vehicle v, NumberFormat numFormat) {
    final km = v.currentKm;

    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.tint,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            v.type == 'mobil' ? Icons.directions_car_filled : Icons.two_wheeler,
            color: AppColors.primaryDark,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                v.brandModel ?? v.plateNumber,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              Text(
                km == null
                    ? v.plateNumber
                    : '${v.plateNumber} • ${numFormat.format(km)} km',
                style: const TextStyle(color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _reminderCard(
    ServiceReminder r,
    DateFormat dateFormat,
    NumberFormat numFormat,
  ) {
    final nextDate = r.lastService?.nextDueDate;
    final nextKm = r.lastService?.nextDueKm;

    return InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Jadwal Servis Berikutnya',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
              if (r.level != ReminderLevel.none)
                StatusBadge(label: r.level.label, color: r.level.color),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            r.message,
            style: TextStyle(
              color: r.level.color,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (nextDate != null) ...[
            const SizedBox(height: 6),
            Text(
              'Tanggal: ${dateFormat.format(nextDate)}',
              style: const TextStyle(color: AppColors.textMuted),
            ),
          ],
          if (nextKm != null)
            Text(
              'Kilometer: ${numFormat.format(nextKm)} km',
              style: const TextStyle(color: AppColors.textMuted),
            ),
        ],
      ),
    );
  }

  Widget _historyItem(
    ServiceHistory h,
    DateFormat dateFormat,
    NumberFormat numFormat,
  ) {
    final date = h.serviceDate;
    final km = h.odometerKm;
    final notes = h.notes;

    return InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  h.serviceType?.name ?? 'Servis',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                date == null ? '-' : dateFormat.format(date),
                style: const TextStyle(color: AppColors.textMuted),
              ),
            ],
          ),
          if (km != null) ...[
            const SizedBox(height: 4),
            Text('${numFormat.format(km)} km'),
          ],
          if (notes != null && notes.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(notes, style: const TextStyle(color: AppColors.textMuted)),
          ],
        ],
      ),
    );
  }

  Widget _content(
    WidgetRef ref,
    Vehicle? vehicle,
    List<ServiceHistory> history,
  ) {
    final dateFormat = DateFormat('d MMM yyyy', 'id_ID');
    final numFormat = NumberFormat.decimalPattern('id_ID');

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(vehicleHistoryProvider(vehicleId));
        await ref.read(vehicleHistoryProvider(vehicleId).future);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          if (vehicle != null) ...[
            _vehicleHeader(vehicle, numFormat),
            const SizedBox(height: 16),
            _reminderCard(buildReminder(vehicle, history), dateFormat, numFormat),
            const SizedBox(height: 24),
          ],
          const Text(
            'Riwayat Servis',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          if (history.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'Belum ada riwayat servis untuk kendaraan ini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ),
            )
          else
            for (final h in history) ...[
              _historyItem(h, dateFormat, numFormat),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(vehicleHistoryProvider(vehicleId));
    final vehicle = ref
        .watch(vehiclesProvider)
        .value
        ?.where((v) => v.id == vehicleId)
        .firstOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Servis')),
      body: historyAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ErrorView(
              message: errorMessage(e),
              onRetry: () => ref.invalidate(vehicleHistoryProvider(vehicleId)),
            ),
          ),
        ),
        data: (history) => _content(ref, vehicle, history),
      ),
    );
  }
}