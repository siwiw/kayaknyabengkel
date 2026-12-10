import '../../../core/network/dio_client.dart';
import '../../../core/network/json_utils.dart';
import '../../../core/network/paging.dart';
import '../domain/booking.dart';
import '../domain/booking_status.dart';
import '../domain/staff_repository.dart';

/// Booking untuk admin dan mekanik lewat API Laravel (E13, detail, E14, E15).
class ApiStaffRepository implements StaffRepository {
  ApiStaffRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<Booking>> getBookingsByDate(DateTime date) async {
    // Server hanya mengirim booking pada tanggal slot yang diminta.
    final items = await getAllPages(
      _api,
      '/bookings',
      query: {'date': dateParam(date)},
    );
    return [for (final j in items) Booking.fromJson(j)];
  }

  @override
  Future<Booking> getBooking(int id) async {
    final body = await _api.get('/bookings/$id');
    return Booking.fromJson(asJsonMap(unwrapData(body)));
  }

  @override
  Future<Booking> updateStatus(
    int id,
    BookingStatus status, {
    int? odometerKm,
    String? note,
  }) async {
    final data = <String, dynamic>{'status': status.apiValue};
    final text = note?.trim();
    if (text != null && text.isNotEmpty) data['note'] = text;
    if (odometerKm != null) data['odometer_km'] = odometerKm;

    final body = await _api.patch('/bookings/$id/status', data: data);
    return Booking.fromJson(asJsonMap(unwrapData(body)));
  }

  @override
  Future<Booking> cancelBooking(int id, {String? reason}) async {
    final data = <String, dynamic>{};
    final text = reason?.trim();
    if (text != null && text.isNotEmpty) data['cancel_reason'] = text;

    final body = await _api.patch('/bookings/$id/cancel', data: data);
    return Booking.fromJson(asJsonMap(unwrapData(body)));
  }
}