import '../../../core/network/dio_client.dart';
import '../../../core/network/json_utils.dart';
import '../domain/catalog_repository.dart';
import '../domain/service_type.dart';

/// Katalog jenis servis lewat API Laravel (E07).
class ApiCatalogRepository implements CatalogRepository {
  ApiCatalogRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<ServiceType>> getServices() async {
    // PERIKSA alamat ini dengan route:list (langkah 3).
    final body = await _api.get('/services');
    final data = unwrapData(body) as List;
    return data.map((e) => ServiceType.fromJson(asJsonMap(e))).toList();
  }
}