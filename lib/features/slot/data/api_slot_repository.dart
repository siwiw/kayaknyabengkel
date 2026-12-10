import '../../../core/network/dio_client.dart';
import '../../../core/network/paging.dart';
import '../domain/slot.dart';
import '../domain/slot_repository.dart';

/// Slot untuk pelanggan lewat API Laravel (E08).
/// Dengan service_id, server hanya mengirim slot yang sisa kuotanya cukup.
class ApiSlotRepository implements SlotRepository {
  ApiSlotRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<Slot>> getSlots({
    required DateTime date,
    required int serviceId,
  }) async {
    final items = await getAllPages(
      _api,
      '/slots',
      query: {'date': dateParam(date), 'service_id': serviceId},
    );
    return [for (final j in items) Slot.fromJson(j)];
  }
}