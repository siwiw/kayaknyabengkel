import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/repository_providers.dart';
import '../../../core/network/auto_refresh.dart';
import '../../slot/presentation/admin_slot_providers.dart';
import '../domain/booking.dart';
import '../domain/booking_status.dart';

/// Booking HARI INI (dipakai layar Tugas mekanik dan rekap). Dimuat ulang
/// otomatis tiap 30 detik.
final staffTodayProvider = FutureProvider.autoDispose<List<Booking>>((ref) {
  autoRefresh(ref);
  return ref.watch(staffRepositoryProvider).getBookingsByDate(DateTime.now());
});

/// Tanggal yang sedang dibuka di menu Booking admin. Awalnya hari ini.
class StaffDateNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  void setDate(DateTime d) => state = DateTime(d.year, d.month, d.day);
}

final staffDateProvider =
    NotifierProvider<StaffDateNotifier, DateTime>(StaffDateNotifier.new);

/// Booking pada SATU tanggal tertentu (E13). Tiap tanggal punya provider
/// sendiri, jadi data tanggal lain tidak pernah ikut tampil.
final adminBookingsProvider =
    FutureProvider.autoDispose.family<List<Booking>, DateTime>((ref, date) {
  autoRefresh(ref);
  return ref.watch(staffRepositoryProvider).getBookingsByDate(date);
});

/// Detail satu booking untuk admin dan mekanik.
final staffBookingProvider = FutureProvider.autoDispose.family<Booking, int>(
  (ref, id) {
    autoRefresh(ref);
    return ref.watch(staffRepositoryProvider).getBooking(id);
  },
);

/// Status perubahan status booking (E15) dan pembatalan oleh admin (E14).
/// null = belum ada, data = booking terbaru, error = AppException.
class UpdateStatusNotifier extends AsyncNotifier<Booking?> {
  @override
  Future<Booking?> build() async => null;

  void _refreshLists(int id) {
    // Berhasil atau ditolak (409), data di layar perlu dimuat ulang.
    ref.invalidate(staffTodayProvider);
    ref.invalidate(adminBookingsProvider);
    ref.invalidate(staffBookingProvider(id));
  }

  Future<void> changeStatus(
    int id,
    BookingStatus status, {
    int? odometerKm,
    String? note,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard<Booking?>(
      () => ref
          .read(staffRepositoryProvider)
          .updateStatus(id, status, odometerKm: odometerKm, note: note),
    );
    _refreshLists(id);
  }

  Future<void> cancelBooking(int id, {String? reason}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard<Booking?>(
      () => ref.read(staffRepositoryProvider).cancelBooking(id, reason: reason),
    );
    _refreshLists(id);
    // Pembatalan membebaskan kuota, jadi daftar slot admin ikut diperbarui.
    ref.invalidate(adminSlotsProvider);
  }

  void reset() => state = const AsyncData(null);
}

final updateStatusProvider =
    AsyncNotifierProvider<UpdateStatusNotifier, Booking?>(
  UpdateStatusNotifier.new,
);