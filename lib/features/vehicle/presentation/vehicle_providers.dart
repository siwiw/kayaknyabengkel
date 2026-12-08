import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/repository_providers.dart';
import '../../booking/presentation/booking_providers.dart';
import '../domain/vehicle.dart';
import '../domain/vehicle_input.dart';

/// Status penyimpanan kendaraan (tambah E05 atau ubah E06).
/// null = belum ada, data = kendaraan tersimpan, error = AppException.
class SaveVehicleNotifier extends AsyncNotifier<Vehicle?> {
  @override
  Future<Vehicle?> build() async => null;

  /// [id] kosong = tambah baru, terisi = ubah.
  Future<void> save(VehicleInput input, {int? id}) async {
    state = const AsyncLoading();
    final repo = ref.read(vehicleRepositoryProvider);
    state = await AsyncValue.guard<Vehicle?>(
      () => id == null
          ? repo.createVehicle(input)
          : repo.updateVehicle(id, input),
    );
    // Daftar kendaraan (Beranda, Booking, layar Kendaraan) perlu dimuat ulang.
    if (state.value != null) ref.invalidate(vehiclesProvider);
  }

  void reset() => state = const AsyncData(null);
}

final saveVehicleProvider =
    AsyncNotifierProvider<SaveVehicleNotifier, Vehicle?>(
  SaveVehicleNotifier.new,
);