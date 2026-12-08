import 'service_type.dart';

abstract class CatalogRepository {
  /// E07
  Future<List<ServiceType>> getServices();
}