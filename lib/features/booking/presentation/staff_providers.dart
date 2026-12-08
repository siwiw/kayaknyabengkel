import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/repository_providers.dart';
import '../domain/booking.dart';
import '../domain/booking_status.dart';

/// Booking hari ini untuk admin dan mekanik (E13).
final staffTodayProvider = FutureProvider.autoDispose<List<Booking>>(
  (ref) =>
      ref.watch(staffRepositoryProvider).getBookingsByDate(DateTime.now()),
);

/// Detail satu booking untuk admin dan mekanik.
final staffBookingProvider = FutureProvider.autoDispose.family<Booking, int>(
  (ref, id) => ref.watch(staffRepositoryProvider).getBooking(id),
);

/// Status perubahan status booking (E15) dan pembatalan oleh admin (E14).
/// null = belum ada, data = booking terbaru, error = AppException.
class UpdateStatusNotifier extends AsyncNotifier<Booking?> {
  @override
  Future<Booking?> build() async => null;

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
    // Data di layar perlu dimuat ulang, juga saat ditolak (409).
    ref.invalidate(staffTodayProvider);
    ref.invalidate(staffBookingProvider(id));
  }

  Future<void> cancelBooking(int id, {String? reason}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard<Booking?>(
      () => ref.read(staffRepositoryProvider).cancelBooking(id, reason: reason),
    );
    ref.invalidate(staffTodayProvider);
    ref.invalidate(staffBookingProvider(id));
  }

  void reset() => state = const AsyncData(null);
}

final updateStatusProvider =
    AsyncNotifierProvider<UpdateStatusNotifier, Booking?>(
  UpdateStatusNotifier.new,
);