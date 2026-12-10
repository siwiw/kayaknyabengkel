import '../../../core/network/dio_client.dart';
import '../../../core/network/json_utils.dart';
import '../../../core/network/paging.dart';
import '../domain/slot.dart';
import '../domain/slot_admin_repository.dart';

/// Kelola slot oleh admin lewat API Laravel (E08, E09, E10).
class ApiSlotAdminRepository implements SlotAdminRepository {
  ApiSlotAdminRepository(this._api);

  final ApiClient _api;

  /// Jam selesai = jam mulai + 2 jam (seperti contoh di kontrak), paling
  /// lambat 23:59. Layar tambah slot hanya menanyakan jam mulai.
  static String _endTime(String startTime) {
    final p = startTime.split(':');
    final start = int.parse(p[0]) * 60 + int.parse(p[1]);
    var end = start + 120;
    if (end > 23 * 60 + 59) end = 23 * 60 + 59;
    final hh = (end ~/ 60).toString().padLeft(2, '0');
    final mm = (end % 60).toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  @override
  Future<List<Slot>> getSlots(DateTime date) async {
    // Tanpa service_id, admin melihat semua slot pada tanggal itu.
    final items = await getAllPages(
      _api,
      '/slots',
      query: {'date': dateParam(date)},
    );
    final list = [for (final j in items) Slot.fromJson(j)]
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    return list;
  }

  @override
  Future<Slot> createSlot({
    required DateTime date,
    required String startTime,
    required int capacityUnits,
  }) async {
    final start = startTime.length >= 5 ? startTime.substring(0, 5) : startTime;
    final body = await _api.post(
      '/slots',
      data: {
        'slot_date': dateParam(date),
        'start_time': start,
        'end_time': _endTime(startTime),
        'capacity_units': capacityUnits,
      },
    );
    return Slot.fromJson(asJsonMap(unwrapData(body)));
  }

  @override
  Future<Slot> updateCapacity(int id, int capacityUnits) async {
    final body = await _api.patch(
      '/slots/$id',
      data: {'capacity_units': capacityUnits},
    );
    return Slot.fromJson(asJsonMap(unwrapData(body)));
  }
}