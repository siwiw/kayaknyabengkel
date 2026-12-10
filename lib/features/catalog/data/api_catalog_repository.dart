import '../../../core/network/dio_client.dart';
import '../../../core/network/paging.dart';
import '../domain/catalog_repository.dart';
import '../domain/service_type.dart';

/// Katalog servis lewat API Laravel (E07).
class ApiCatalogRepository implements CatalogRepository {
  ApiCatalogRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<ServiceType>> getServices() async {
    final items = await getAllPages(_api, '/services');
    return [for (final j in items) ServiceType.fromJson(j)];
  }
}