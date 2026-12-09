import '../../../core/network/dio_client.dart';
import '../../../core/network/json_utils.dart';
import '../domain/slot.dart';
import '../domain/slot_repository.dart';

/// Slot booking lewat API Laravel (E08).
class ApiSlotRepository implements SlotRepository {
  ApiSlotRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<Slot>> getSlots({
    required DateTime date,
    required int serviceId,
  }) async {
    final d = date.toIso8601String().substring(0, 10); // yyyy-MM-dd
    // PERIKSA alamat dan nama parameter dengan route:list (langkah 3).
    final body = await _api.get(
      '/slots',
      query: {'date': d, 'service_id': serviceId},
    );
    final data = unwrapData(body) as List;
    return data.map((e) => Slot.fromJson(asJsonMap(e))).toList();
  }
}