import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/repository_providers.dart';
import '../../booking/presentation/booking_providers.dart';
import '../domain/service_history.dart';
import '../domain/service_reminder.dart';

/// Riwayat servis satu kendaraan (E16).
final vehicleHistoryProvider =
    FutureProvider.autoDispose.family<List<ServiceHistory>, int>(
  (ref, vehicleId) =>
      ref.watch(historyRepositoryProvider).getHistory(vehicleId),
);

/// Pengingat servis semua kendaraan, yang paling mendesak di urutan pertama.
/// Ikut dihitung ulang saat daftar kendaraan berubah (misalnya kilometer
/// diperbarui).
final remindersProvider =
    FutureProvider.autoDispose<List<ServiceReminder>>((ref) async {
  final vehicles = await ref.watch(vehiclesProvider.future);
  final repo = ref.watch(historyRepositoryProvider);

  final reminders = await Future.wait(
    vehicles.map((v) async => buildReminder(v, await repo.getHistory(v.id))),
  );

  return [...reminders]..sort((a, b) => a.urgency.compareTo(b.urgency));
});