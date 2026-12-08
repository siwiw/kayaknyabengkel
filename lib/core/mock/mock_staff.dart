import '../../features/auth/domain/user_role.dart';
import '../../features/booking/domain/booking.dart';
import '../../features/booking/domain/booking_status.dart';
import '../../features/booking/domain/booking_status_log.dart';
import '../../features/booking/domain/staff_repository.dart';
import '../../features/catalog/domain/service_type.dart';
import '../../features/slot/domain/slot.dart';
import '../../features/vehicle/domain/vehicle.dart';
import '../error/app_exception.dart';

/// Data booking bengkel palsu untuk admin dan mekanik.
/// Dibuang saat repository API sudah siap.
class MockStaff implements StaffRepository {
  MockStaff() {
    _seed();
  }

  static const _latency = Duration(milliseconds: 500);

  final List<Booking> _bookings = [];

  void _seed() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final key = today.year * 10000 + today.month * 100 + today.day;
    DateTime at(int h, int m) =>
        DateTime(today.year, today.month, today.day, h, m);

    const oli = ServiceType(id: 1, name: 'Ganti Oli');
    const ringan = ServiceType(id: 2, name: 'Servis Ringan');
    const berkala = ServiceType(id: 3, name: 'Servis Berkala');

    const beat = Vehicle(
      id: 12,
      plateNumber: 'AA 1234 IQ',
      type: 'motor',
      brandModel: 'Honda Beat',
      currentKm: 18000,
    );
    const nmax = Vehicle(
      id: 13,
      plateNumber: 'AB 5678 CD',
      type: 'motor',
      brandModel: 'Yamaha NMAX',
      currentKm: 9500,
    );
    const vario = Vehicle(
      id: 21,
      plateNumber: 'B 4321 KL',
      type: 'motor',
      brandModel: 'Honda Vario',
      currentKm: 25000,
    );
    const satria = Vehicle(
      id: 22,
      plateNumber: 'D 8888 XX',
      type: 'motor',
      brandModel: 'Suzuki Satria',
      currentKm: 40000,
    );
    const avanza = Vehicle(
      id: 23,
      plateNumber: 'B 1234 XYZ',
      type: 'mobil',
      brandModel: 'Toyota Avanza',
      currentKm: 60000,
    );
    const aerox = Vehicle(
      id: 24,
      plateNumber: 'N 2468 AB',
      type: 'motor',
      brandModel: 'Yamaha Aerox',
      currentKm: 12000,
    );

    Booking make(
      int id,
      BookingStatus status,
      Vehicle vehicle,
      ServiceType service,
      String start,
      List<(BookingStatus, int, int)> steps, {
      String? note,
    }) {
      return Booking(
        id: id,
        code: 'BK-$key-${(id - 500).toString().padLeft(3, '0')}',
        status: status,
        userId: 7,
        vehicleId: vehicle.id,
        serviceTypeId: service.id,
        slotId: id,
        customerNote: note,
        createdAt: at(steps.first.$2, steps.first.$3),
        vehicle: vehicle,
        serviceType: service,
        slot: Slot(
          id: id,
          slotDate: today,
          startTime: start,
          capacityUnits: 3,
          usedUnits: 1,
        ),
        statusLogs: [
          for (final s in steps)
            BookingStatusLog(status: s.$1, createdAt: at(s.$2, s.$3)),
        ],
      );
    }

    _bookings.addAll([
      make(
        501,
        BookingStatus.dibooking,
        avanza,
        berkala,
        '14:00:00',
        [(BookingStatus.dibooking, 8, 40)],
      ),
      make(
        502,
        BookingStatus.diterima,
        beat,
        oli,
        '09:00:00',
        [
          (BookingStatus.dibooking, 8, 10),
          (BookingStatus.diterima, 8, 50),
        ],
        note: 'Motor bunyi kasar saat start',
      ),
      make(
        503,
        BookingStatus.diperiksa,
        nmax,
        ringan,
        '10:00:00',
        [
          (BookingStatus.dibooking, 8, 20),
          (BookingStatus.diterima, 9, 40),
          (BookingStatus.diperiksa, 10, 5),
        ],
      ),
      make(
        504,
        BookingStatus.menungguPersetujuan,
        vario,
        berkala,
        '11:00:00',
        [
          (BookingStatus.dibooking, 8, 0),
          (BookingStatus.diterima, 10, 50),
          (BookingStatus.diperiksa, 11, 5),
          (BookingStatus.menungguPersetujuan, 11, 30),
        ],
        note: 'Rem belakang kurang pakem',
      ),
      make(
        505,
        BookingStatus.dikerjakan,
        satria,
        oli,
        '13:00:00',
        [
          (BookingStatus.dibooking, 9, 30),
          (BookingStatus.diterima, 12, 50),
          (BookingStatus.diperiksa, 13, 5),
          (BookingStatus.dikerjakan, 13, 20),
        ],
      ),
      make(
        506,
        BookingStatus.selesai,
        beat,
        ringan,
        '08:00:00',
        [
          (BookingStatus.dibooking, 7, 30),
          (BookingStatus.diterima, 8, 0),
          (BookingStatus.diperiksa, 8, 10),
          (BookingStatus.dikerjakan, 8, 30),
          (BookingStatus.selesai, 9, 30),
        ],
      ),
      make(
        507,
        BookingStatus.dibooking,
        aerox,
        ringan,
        '08:30:00',
        [(BookingStatus.dibooking, 7, 50)],
        note: 'Rantai berisik',
      ),
    ]);
  }

  AppException _notFound() => AppException(
        type: ErrorType.notFound,
        message: 'Booking tidak ditemukan',
        statusCode: 404,
      );

  @override
  Future<List<Booking>> getBookingsByDate(DateTime date) async {
    await Future<void>.delayed(_latency);
    final day = DateTime(date.year, date.month, date.day);

    final list = _bookings.where((b) => b.slot?.slotDate == day).toList()
      ..sort(
        (a, b) =>
            (a.slot?.startTime ?? '').compareTo(b.slot?.startTime ?? ''),
      );
    return list;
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
  Future<Booking> updateStatus(
    int id,
    BookingStatus status, {
    int? odometerKm, String? note,
  }) async {
    await Future<void>.delayed(_latency);

    final index = _bookings.indexWhere((b) => b.id == id);
    if (index < 0) throw _notFound();
    final current = _bookings[index];

    // Meniru server: transisi harus sesuai Tabel 15 (409 bila tidak valid).
    if (!current.status.nextFor(UserRole.admin).contains(status)) {
      throw AppException(
        type: ErrorType.conflict,
        message:
            'Perubahan status tidak valid: ${current.status.label} ke ${status.label}',
        statusCode: 409,
      );
    }

    final updated = Booking(
      id: current.id,
      code: current.code,
      status: status,
      userId: current.userId,
      vehicleId: current.vehicleId,
      serviceTypeId: current.serviceTypeId,
      slotId: current.slotId,
      mechanicId: current.mechanicId,
      customerNote: current.customerNote,
      odometerKm: odometerKm ?? current.odometerKm,
      cancelReason: current.cancelReason,
      createdAt: current.createdAt,
      vehicle: current.vehicle,
      serviceType: current.serviceType,
      slot: current.slot,
      statusLogs: [
        ...current.statusLogs,
        BookingStatusLog(status: status, createdAt: DateTime.now(), note: note),
      ],
    );
    _bookings[index] = updated;
    return updated;
  }

  @override
  Future<Booking> cancelBooking(int id, {String? reason}) async {
    await Future<void>.delayed(_latency);

    final index = _bookings.indexWhere((b) => b.id == id);
    if (index < 0) throw _notFound();
    final current = _bookings[index];

    // Tabel 15: pembatalan hanya dari "dibooking".
    if (current.status != BookingStatus.dibooking) {
      throw AppException(
        type: ErrorType.conflict,
        message: 'Hanya booking berstatus Dibooking yang dapat dibatalkan',
        statusCode: 409,
      );
    }

    final updated = current.copyWith(
      status: BookingStatus.dibatalkan,
      cancelReason: reason,
      statusLogs: [
        ...current.statusLogs,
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
}