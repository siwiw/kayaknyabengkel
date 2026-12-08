import 'slot.dart';

/// Pengelolaan slot oleh admin (KF-07).
abstract class SlotAdminRepository {
  /// E08 untuk admin: semua slot pada [date].
  Future<List<Slot>> getSlots(DateTime date);

  /// E09. Melempar AppException validation (422) bila kapasitas tidak
  /// valid, tanggal sudah lewat, atau jam yang sama sudah ada.
  /// [startTime] berformat "HH:mm:ss".
  Future<Slot> createSlot({
    required DateTime date,
    required String startTime,
    required int capacityUnits,
  });

  /// E10. Melempar AppException: validation (422) bila kapasitas kurang
  /// dari kuota terpakai, atau notFound (404).
  Future<Slot> updateCapacity(int id, int capacityUnits);
}