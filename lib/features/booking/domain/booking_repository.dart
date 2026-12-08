import 'booking.dart';

abstract class BookingRepository {
  /// E11. Melempar AppException: conflict (409, slot penuh)
  /// atau validation (422).
  Future<Booking> createBooking({
    required int vehicleId,
    required int serviceTypeId,
    required int slotId,
    String? customerNote,
  });

  /// E12: daftar booking milik pelanggan yang login, terbaru di atas.
  Future<List<Booking>> getMyBookings();

  /// Detail satu booking. Endpoint GET /bookings/{id} masih diminta ke
  /// backend. Kalau belum ada, implementasi API mengambil dari E12.
  Future<Booking> getBooking(int id);

  /// E14. Melempar AppException: conflict (409, status atau waktu tidak
  /// memenuhi syarat) atau notFound (404).
  Future<Booking> cancelBooking(int id, {String? reason});
}