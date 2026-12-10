
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/repository_providers.dart';
import '../../catalog/domain/service_type.dart';
import '../../slot/domain/slot.dart';
import '../../vehicle/domain/vehicle.dart';
import '../../../core/network/auto_refresh.dart'; 
import '../domain/booking.dart';
import 'staff_providers.dart';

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

/// Daftar booking milik pelanggan.
final myBookingsProvider = FutureProvider.autoDispose<List<Booking>>(
  (ref) { autoRefresh(ref); return ref.watch(bookingRepositoryProvider).getMyBookings(); },
);

/// Detail satu booking berdasarkan ID.
final bookingDetailProvider =
    FutureProvider.autoDispose.family<Booking, int>(
  (ref, id) { autoRefresh(ref); return ref.watch(bookingRepositoryProvider).getBooking(id); },
);

/// Status pembuatan booking.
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

    if (state.value != null) {
      ref.invalidate(myBookingsProvider);
      ref.invalidate(slotsProvider);
    }
  }

  void reset() => state = const AsyncData(null);
}

final createBookingProvider =
    AsyncNotifierProvider<CreateBookingNotifier, Booking?>(
  CreateBookingNotifier.new,
);

/// Status pembatalan booking.
class CancelBookingNotifier extends AsyncNotifier<Booking?> {
  @override
  Future<Booking?> build() async => null;

  Future<void> cancel(int id, {String? reason}) async {
    state = const AsyncLoading();

    state = await AsyncValue.guard<Booking?>(
      () => ref.read(bookingRepositoryProvider).cancelBooking(
            id,
            reason: reason,
          ),
    );

    if (state.value != null) {
      ref.invalidate(myBookingsProvider);
      ref.invalidate(bookingDetailProvider(id));
      ref.invalidate(slotsProvider);
    }
  }

  void reset() => state = const AsyncData(null);
}

final cancelBookingProvider =
    AsyncNotifierProvider<CancelBookingNotifier, Booking?>(
  CancelBookingNotifier.new,
);
