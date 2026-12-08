import '../../features/booking/domain/booking.dart';
import '../../features/booking/domain/booking_repository.dart';
import '../../features/booking/domain/booking_status.dart';
import '../../features/booking/domain/booking_status_log.dart';
import '../../features/catalog/domain/catalog_repository.dart';
import '../../features/catalog/domain/service_type.dart';
import '../../features/slot/domain/slot.dart';
import '../../features/slot/domain/slot_repository.dart';
import '../../features/vehicle/domain/vehicle.dart';
import '../../features/vehicle/domain/vehicle_input.dart';
import '../../features/vehicle/domain/vehicle_repository.dart';
import '../error/app_exception.dart';

/// Backend palsu untuk pengembangan. Menyimpan data di memori.
/// Dibuang saat repository API sudah siap.
class MockBackend
    implements
        VehicleRepository,
        CatalogRepository,
        SlotRepository,
        BookingRepository {
  MockBackend() {
    _seed();
  }

  static const _latency = Duration(milliseconds: 500);

  final List<Vehicle> _vehicles = [
    const Vehicle(
      id: 12,
      plateNumber: 'AA 1234 IQ',
      userId: 7,
      type: 'motor',
      brandModel: 'Honda Beat',
      year: 2021,
      currentKm: 18000,
    ),
    const Vehicle(
      id: 13,
      plateNumber: 'AB 5678 CD',
      userId: 7,
      type: 'motor',
      brandModel: 'Yamaha NMAX',
      year: 2022,
      currentKm: 9500,
    ),
  ];

  static const _services = [
    ServiceType(
      id: 1,
      name: 'Ganti Oli',
      slotUnits: 1,
      durationMinutes: 30,
      intervalDays: 60,
      intervalKm: 2000,
    ),
    ServiceType(
      id: 2,
      name: 'Servis Ringan',
      slotUnits: 1,
      durationMinutes: 60,
      intervalDays: 90,
      intervalKm: 3000,
    ),
    ServiceType(
      id: 3,
      name: 'Servis Berkala',
      slotUnits: 1,
      durationMinutes: 90,
      intervalDays: 180,
      intervalKm: 5000,
    ),
  ];

  /// (jam mulai, kapasitas, terpakai). Sisa: 2, 1, 0 (penuh), 3.
  static const _template = [
    ('09:00:00', 3, 1),
    ('10:00:00', 2, 1),
    ('11:00:00', 2, 2),
    ('13:00:00', 4, 1),
  ];

  /// Kuota tambahan yang terpakai oleh booking yang dibuat saat aplikasi jalan.
  final Map<int, int> _extraUsed = {};
  final Map<int, int> _dailyCounter = {};
  final List<Booking> _bookings = [];
  bool _raceTriggered = false;
  int _nextBookingId = 100;
  int _nextVehicleId = 20;

  int _dayKey(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

  // Id slot = (yyyyMMdd * 10) + nomor urut jam. Dapat dibaca balik.
  int _slotId(DateTime day, int index) => _dayKey(day) * 10 + index;

  Slot _buildSlot(DateTime day, int index) {
    final t = _template[index];
    final id = _slotId(day, index);
    final total = t.$3 + (_extraUsed[id] ?? 0);
    final used = total > t.$2 ? t.$2 : total;
    return Slot(
      id: id,
      slotDate: day,
      startTime: t.$1,
      capacityUnits: t.$2,
      usedUnits: used,
    );
  }

  Slot? _slotById(int slotId) {
    final index = slotId % 10;
    final dayNumber = slotId ~/ 10;
    if (index >= _template.length || dayNumber < 20000101) return null;
    final day = DateTime(
      dayNumber ~/ 10000,
      (dayNumber ~/ 100) % 100,
      dayNumber % 100,
    );
    return _buildSlot(day, index);
  }

  DateTime _startsAt(Slot s) {
    final p = s.startTime.split(':');
    return DateTime(
      s.slotDate.year,
      s.slotDate.month,
      s.slotDate.day,
      int.parse(p[0]),
      int.parse(p[1]),
    );
  }

  /// Satu booking awal berstatus "dikerjakan", hari ini jam 10.00,
  /// seperti contoh di desain Figma.
  void _seed() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final key = _dayKey(today);
    final slot = _buildSlot(today, 1);
    DateTime at(int h, int m) => DateTime(today.year, today.month, today.day, h, m);

    _dailyCounter[key] = 3;
    _bookings.add(
      Booking(
        id: 1,
        code: 'BK-$key-003',
        status: BookingStatus.dikerjakan,
        userId: 7,
        vehicleId: 12,
        serviceTypeId: 1,
        slotId: slot.id,
        createdAt: at(9, 15),
        vehicle: _vehicles[0],
        serviceType: _services[0],
        slot: slot,
        statusLogs: [
          BookingStatusLog(status: BookingStatus.dibooking, createdAt: at(9, 15)),
          BookingStatusLog(status: BookingStatus.diterima, createdAt: at(9, 55)),
          BookingStatusLog(status: BookingStatus.diperiksa, createdAt: at(10, 5)),
          BookingStatusLog(status: BookingStatus.dikerjakan, createdAt: at(10, 20)),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- Kendaraan

  String _normalizePlate(String s) =>
      s.trim().toUpperCase().replaceAll(RegExp(r'\s+'), ' ');

  String _plateKey(String s) => s.toUpperCase().replaceAll(RegExp(r'\s+'), '');

  /// Meniru validasi server (422). [exceptId] = kendaraan yang sedang diubah.
  void _validateVehicle(VehicleInput input, {int? exceptId}) {
    final errors = <String, String>{};

    final plate = _normalizePlate(input.plateNumber);
    if (plate.isEmpty) {
      errors['plate_number'] = 'Nomor polisi wajib diisi';
    } else if (_vehicles.any(
      (v) => v.id != exceptId && _plateKey(v.plateNumber) == _plateKey(plate),
    )) {
      errors['plate_number'] = 'Nomor polisi sudah terdaftar';
    }

    if (input.brandModel.trim().isEmpty) {
      errors['brand_model'] = 'Merek dan model wajib diisi';
    }

    final year = input.year;
    if (year != null && (year < 1980 || year > DateTime.now().year + 1)) {
      errors['year'] = 'Tahun tidak valid';
    }

    final km = input.currentKm;
    if (km != null && km < 0) {
      errors['current_km'] = 'Kilometer tidak valid';
    }

    if (errors.isNotEmpty) {
      throw AppException(
        type: ErrorType.validation,
        message: errors.values.first,
        statusCode: 422,
        fieldErrors: errors,
      );
    }
  }

  @override
  Future<List<Vehicle>> getVehicles() async {
    await Future<void>.delayed(_latency);
    return List.unmodifiable(_vehicles);
  }

  @override
  Future<Vehicle> createVehicle(VehicleInput input) async {
    await Future<void>.delayed(_latency);
    _validateVehicle(input);

    final vehicle = Vehicle(
      id: _nextVehicleId++,
      plateNumber: _normalizePlate(input.plateNumber),
      userId: 7,
      type: input.type,
      brandModel: input.brandModel.trim(),
      year: input.year,
      currentKm: input.currentKm,
    );
    _vehicles.add(vehicle);
    return vehicle;
  }

  @override
  Future<Vehicle> updateVehicle(int id, VehicleInput input) async {
    await Future<void>.delayed(_latency);

    final index = _vehicles.indexWhere((v) => v.id == id);
    if (index < 0) {
      throw AppException(
        type: ErrorType.notFound,
        message: 'Kendaraan tidak ditemukan',
        statusCode: 404,
      );
    }
    _validateVehicle(input, exceptId: id);

    final updated = Vehicle(
      id: id,
      plateNumber: _normalizePlate(input.plateNumber),
      userId: _vehicles[index].userId,
      type: input.type,
      brandModel: input.brandModel.trim(),
      year: input.year,
      currentKm: input.currentKm,
    );
    _vehicles[index] = updated;
    return updated;
  }

  // ------------------------------------------------------- Katalog dan slot

  @override
  Future<List<ServiceType>> getServices() async {
    await Future<void>.delayed(_latency);
    return _services;
  }

  @override
  Future<List<Slot>> getSlots({
    required DateTime date,
    required int serviceId,
  }) async {
    await Future<void>.delayed(_latency);
    final day = DateTime(date.year, date.month, date.day);
    return [for (var i = 0; i < _template.length; i++) _buildSlot(day, i)];
  }

  // ------------------------------------------------------------------ Booking

  @override
  Future<Booking> createBooking({
    required int vehicleId,
    required int serviceTypeId,
    required int slotId,
    String? customerNote,
  }) async {
    await Future<void>.delayed(_latency);

    Vehicle? vehicle;
    for (final v in _vehicles) {
      if (v.id == vehicleId) vehicle = v;
    }
    if (vehicle == null) {
      throw AppException(
        type: ErrorType.validation,
        message: 'Kendaraan tidak ditemukan',
        statusCode: 422,
        fieldErrors: const {'vehicle_id': 'Kendaraan tidak ditemukan'},
      );
    }

    ServiceType? service;
    for (final s in _services) {
      if (s.id == serviceTypeId) service = s;
    }
    if (service == null) {
      throw AppException(
        type: ErrorType.validation,
        message: 'Jenis servis tidak ditemukan',
        statusCode: 422,
      );
    }

    final slot = _slotById(slotId);
    if (slot == null) {
      throw AppException(
        type: ErrorType.validation,
        message: 'Slot tidak ditemukan',
        statusCode: 422,
      );
    }

    // Simulasi pelanggan lain merebut slot terakhir: percobaan pertama
    // pada slot 13.00 ditolak, lalu slot itu penuh. Untuk menguji 409.
    if (slotId % 10 == 3 && !_raceTriggered) {
      _raceTriggered = true;
      _extraUsed[slot.id] = slot.capacityUnits;
      throw _slotFull();
    }

    if (slot.remainingUnits < service.slotUnits) {
      throw _slotFull();
    }

    _extraUsed[slot.id] = (_extraUsed[slot.id] ?? 0) + service.slotUnits;

    final key = _dayKey(slot.slotDate);
    final number = (_dailyCounter[key] ?? 0) + 1;
    _dailyCounter[key] = number;
    final code = 'BK-$key-${number.toString().padLeft(3, '0')}';
    final now = DateTime.now();

    final booking = Booking(
      id: _nextBookingId++,
      code: code,
      status: BookingStatus.dibooking,
      userId: 7,
      vehicleId: vehicle.id,
      serviceTypeId: service.id,
      slotId: slot.id,
      customerNote: customerNote,
      createdAt: now,
      vehicle: vehicle,
      serviceType: service,
      slot: _slotById(slot.id),
      statusLogs: [
        BookingStatusLog(status: BookingStatus.dibooking, createdAt: now),
      ],
    );
    _bookings.insert(0, booking);
    return booking;
  }

  @override
  Future<List<Booking>> getMyBookings() async {
    await Future<void>.delayed(_latency);
    return List.unmodifiable(_bookings);
  }

  @override
  Future<Booking> getBooking(int id) async {
    await Future<void>.delayed(_latency);
    for (final b in _bookings) {
      if (b.id == id) return b;
    }
    throw _notFound();
  }

  @override
  Future<Booking> cancelBooking(int id, {String? reason}) async {
    await Future<void>.delayed(_latency);

    final index = _bookings.indexWhere((b) => b.id == id);
    if (index < 0) throw _notFound();
    final booking = _bookings[index];

    if (!booking.status.canCustomerCancel) {
      throw AppException(
        type: ErrorType.conflict,
        message: 'Booking sudah diproses dan tidak dapat dibatalkan',
        statusCode: 409,
      );
    }

    final slot = booking.slot;
    if (slot != null &&
        _startsAt(slot).difference(DateTime.now()) < const Duration(hours: 2)) {
      throw AppException(
        type: ErrorType.conflict,
        message: 'Pembatalan hanya bisa dilakukan lebih dari 2 jam sebelum jadwal',
        statusCode: 409,
      );
    }

    // Kembalikan kuota slot.
    final slotId = booking.slotId;
    if (slotId != null) {
      final units = booking.serviceType?.slotUnits ?? 1;
      final left = (_extraUsed[slotId] ?? 0) - units;
      _extraUsed[slotId] = left < 0 ? 0 : left;
    }

    final updated = booking.copyWith(
      status: BookingStatus.dibatalkan,
      cancelReason: reason,
      slot: slotId == null ? null : _slotById(slotId),
      statusLogs: [
        ...booking.statusLogs,
        BookingStatusLog(
          status: BookingStatus.dibatalkan,
          createdAt: DateTime.now(),
          note: reason,
        ),
      ],
    );
    _bookings[index] = updated;
    return updated;
  }

  AppException _slotFull() => AppException(
        type: ErrorType.conflict,
        message: 'Slot sudah penuh, silakan pilih slot lain',
        statusCode: 409,
      );

  AppException _notFound() => AppException(
        type: ErrorType.notFound,
        message: 'Booking tidak ditemukan',
        statusCode: 404,
      );
}