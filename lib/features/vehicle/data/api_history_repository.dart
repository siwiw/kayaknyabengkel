import '../../../core/network/dio_client.dart';
import '../../../core/network/paging.dart';
import '../domain/history_repository.dart';
import '../domain/service_history.dart';

/// Riwayat servis lewat API Laravel (E16).
class ApiHistoryRepository implements HistoryRepository {
  ApiHistoryRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<ServiceHistory>> getHistory(int vehicleId) async {
    final items = await getAllPages(_api, '/vehicles/$vehicleId/history');
    return [for (final j in items) ServiceHistory.fromJson(j)];
  }
}