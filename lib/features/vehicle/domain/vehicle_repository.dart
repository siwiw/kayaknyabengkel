import 'vehicle.dart';
import 'vehicle_input.dart';

abstract class VehicleRepository {
  /// E04
  Future<List<Vehicle>> getVehicles();

  /// E05. Melempar AppException validation (422) bila data tidak valid
  /// atau nomor polisi sudah terdaftar.
  Future<Vehicle> createVehicle(VehicleInput input);

  /// E06. Melempar AppException notFound (404) atau validation (422).
  Future<Vehicle> updateVehicle(int id, VehicleInput input);
}