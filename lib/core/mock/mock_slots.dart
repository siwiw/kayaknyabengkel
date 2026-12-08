import '../../features/slot/domain/slot.dart';
import '../../features/slot/domain/slot_admin_repository.dart';
import '../error/app_exception.dart';

/// Data slot palsu untuk admin. Dibuang saat repository API sudah siap.
class MockSlots implements SlotAdminRepository {
  MockSlots() {
    _seed();
  }

  static const _latency = Duration(milliseconds: 500);
  static const _maxCapacity = 20;

  final Map<int, List<Slot>> _byDay = {};
  int _nextId = 1000;

  static int _dayKey(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

  DateTime _today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  /// Hari ini sampai 6 hari ke depan berisi 4 slot. Setelah itu kosong.
  void _seed() {
    final today = _today();
    const template = [
      ('09:00:00', 3, 1),
      ('10:00:00', 2, 1),
      ('11:00:00', 2, 2),
      ('13:00:00', 4, 1),
    ];

    for (var i = 0; i < 7; i++) {
      final day = DateTime(today.year, today.month, today.day + i);
      _byDay[_dayKey(day)] = [
        for (final t in template)
          Slot(
            id: _nextId++,
            slotDate: day,
            startTime: t.$1,
            capacityUnits: t.$2,
            usedUnits: t.$3,
          ),
      ];
    }
  }

  AppException _validation(Map<String, String> errors) => AppException(
        type: ErrorType.validation,
        message: errors.values.first,
        statusCode: 422,
        fieldErrors: errors,
      );

  @override
  Future<List<Slot>> getSlots(DateTime date) async {
    await Future<void>.delayed(_latency);
    final list = [...(_byDay[_dayKey(date)] ?? const <Slot>[])]
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    return list;
  }

  @override
  Future<Slot> createSlot({
    required DateTime date,
    required String startTime,
    required int capacityUnits,
  }) async {
    await Future<void>.delayed(_latency);

    final day = DateTime(date.year, date.month, date.day);
    final errors = <String, String>{};

    if (day.isBefore(_today())) {
      errors['slot_date'] = 'Tanggal tidak boleh di masa lalu';
    }
    if (capacityUnits < 1 || capacityUnits > _maxCapacity) {
      errors['capacity_units'] = 'Kapasitas harus antara 1 dan $_maxCapacity';
    }
    final list = _byDay.putIfAbsent(_dayKey(day), () => <Slot>[]);
    if (list.any((s) => s.startTime == startTime)) {
      errors['start_time'] = 'Slot pada jam ini sudah ada';
    }
    if (errors.isNotEmpty) throw _validation(errors);

    final slot = Slot(
      id: _nextId++,
      slotDate: day,
      startTime: startTime,
      capacityUnits: capacityUnits,
      usedUnits: 0,
    );
    list.add(slot);
    return slot;
  }

  @override
  Future<Slot> updateCapacity(int id, int capacityUnits) async {
    await Future<void>.delayed(_latency);

    for (final entry in _byDay.entries) {
      final index = entry.value.indexWhere((s) => s.id == id);
      if (index < 0) continue;
      final current = entry.value[index];

      final errors = <String, String>{};
      if (capacityUnits < 1 || capacityUnits > _maxCapacity) {
        errors['capacity_units'] =
            'Kapasitas harus antara 1 dan $_maxCapacity';
      } else if (capacityUnits < current.usedUnits) {
        errors['capacity_units'] =
            'Kapasitas tidak boleh kurang dari kuota terpakai (${current.usedUnits})';
      }
      if (errors.isNotEmpty) throw _validation(errors);

      final updated = Slot(
        id: current.id,
        slotDate: current.slotDate,
        startTime: current.startTime,
        endTime: current.endTime,
        capacityUnits: capacityUnits,
        usedUnits: current.usedUnits,
      );
      entry.value[index] = updated;
      return updated;
    }

    throw AppException(
      type: ErrorType.notFound,
      message: 'Slot tidak ditemukan',
      statusCode: 404,
    );
  }
}