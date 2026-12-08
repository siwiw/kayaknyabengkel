import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/repository_providers.dart';
import '../../catalog/domain/service_type.dart';
import '../../slot/domain/slot.dart';
import '../../vehicle/domain/vehicle.dart';
import '../domain/booking.dart';

final vehiclesProvider = FutureProvider.autoDispose<List<Vehicle>>(
  (ref) => ref.watch(vehicleRepositoryProvider).getVehicles(),
);

final servicesProvider = FutureProvider.autoDispose<List<ServiceType>>(
  (ref) => ref.watch(catalogRepositoryProvider).getServices(),
);

typedef SlotQuery = ({DateTime date, int serviceId});

final slotsProvider =
    FutureProvider.autoDispose.family<List<Slot>, SlotQuery>(
  (ref, query) => ref
      .watch(slotRepositoryProvider)
      .getSlots(date: query.date, serviceId: query.serviceId),
);

/// Daftar booking milik pelanggan (E12), terbaru di atas.
final myBookingsProvider = FutureProvider.autoDispose<List<Booking>>(
  (ref) => ref.watch(bookingRepositoryProvider).getMyBookings(),
);

/// Detail satu booking berdasarkan id.
final bookingDetailProvider =
    FutureProvider.autoDispose.family<Booking, int>(
  (ref, id) => ref.watch(bookingRepositoryProvider).getBooking(id),
);

/// Status pembuatan booking: null = belum ada, data = booking baru,
/// loading = sedang dikirim, error = AppException.
class CreateBookingNotifier extends AsyncNotifier<Booking?> {
  @override
  Future<Booking?> build() async => null;

  Future<void> submit({
    required int vehicleId,
    required int serviceTypeId,
    required int slotId,
    String? customerNote,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard<Booking?>(
      () => ref.read(bookingRepositoryProvider).createBooking(
            vehicleId: vehicleId,
            serviceTypeId: serviceTypeId,
            slotId: slotId,
            customerNote: customerNote,
          ),
    );
    // Booking baru harus muncul di Beranda dan daftar booking.
    if (state.value != null) ref.invalidate(myBookingsProvider);
  }

  void reset() => state = const AsyncData(null);
}

final createBookingProvider =
    AsyncNotifierProvider<CreateBookingNotifier, Booking?>(
  CreateBookingNotifier.new,
);

/// Status pembatalan booking (E14).
class CancelBookingNotifier extends AsyncNotifier<Booking?> {
  @override
  Future<Booking?> build() async => null;

  Future<void> cancel(int id, {String? reason}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard<Booking?>(
      () => ref.read(bookingRepositoryProvider).cancelBooking(id, reason: reason),
    );
    // Berhasil atau ditolak (409), data di layar perlu dimuat ulang.
    ref.invalidate(myBookingsProvider);
    ref.invalidate(bookingDetailProvider(id));
  }

  void reset() => state = const AsyncData(null);
}

final cancelBookingProvider =
    AsyncNotifierProvider<CancelBookingNotifier, Booking?>(
  CancelBookingNotifier.new,
);