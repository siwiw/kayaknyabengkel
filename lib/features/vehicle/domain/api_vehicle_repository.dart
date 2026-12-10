import '../../../core/network/dio_client.dart';
import '../../../core/network/json_utils.dart';
import '../../../core/network/paging.dart';
import '../domain/vehicle.dart';
import '../domain/vehicle_input.dart';
import '../domain/vehicle_repository.dart';

/// Kendaraan lewat API Laravel (E04, E05, E06).
class ApiVehicleRepository implements VehicleRepository {
  ApiVehicleRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<Vehicle>> getVehicles() async {
    final items = await getAllPages(_api, '/vehicles');
    return [for (final j in items) Vehicle.fromJson(j)];
  }

  @override
  Future<Vehicle> createVehicle(VehicleInput input) async {
    final body = await _api.post('/vehicles', data: input.toJson());
    return Vehicle.fromJson(asJsonMap(unwrapData(body)));
  }

  @override
  Future<Vehicle> updateVehicle(int id, VehicleInput input) async {
    final body = await _api.put('/vehicles/$id', data: input.toJson());
    return Vehicle.fromJson(asJsonMap(unwrapData(body)));
  }
}