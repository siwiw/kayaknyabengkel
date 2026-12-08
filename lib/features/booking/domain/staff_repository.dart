import 'booking.dart';
import 'booking_status.dart';

/// Akses data booking untuk admin dan mekanik.
abstract class StaffRepository {
  /// E13: daftar booking pada [date].
  Future<List<Booking>> getBookingsByDate(DateTime date);

  /// GET /bookings/{id}.
  Future<Booking> getBooking(int id);

  /// E15. Melempar AppException: conflict (409, perubahan status tidak valid),
  /// forbidden (403), atau validation (422).
  ///
  /// [note] wajib bila [status] = menunggu_persetujuan. [odometerKm] opsional,
  /// dipakai saat status selesai.
  Future<Booking> updateStatus(
    int id,
    BookingStatus status, {
    int? odometerKm,
    String? note,
  });

  /// E14 oleh admin. Melempar AppException: conflict (409) bila status
  /// bukan "dibooking", atau notFound (404).
  Future<Booking> cancelBooking(int id, {String? reason});
}