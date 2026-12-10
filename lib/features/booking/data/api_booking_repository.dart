import '../../../core/network/dio_client.dart';
import '../../../core/network/json_utils.dart';
import '../../../core/network/paging.dart';
import '../domain/booking.dart';
import '../domain/booking_repository.dart';

/// Booking pelanggan lewat API Laravel (E11, E12, detail, E14).
class ApiBookingRepository implements BookingRepository {
  ApiBookingRepository(this._api);

  final ApiClient _api;

  @override
  Future<Booking> createBooking({
    required int vehicleId,
    required int serviceTypeId,
    required int slotId,
    String? customerNote,
  }) async {
    final data = <String, dynamic>{
      'vehicle_id': vehicleId,
      'service_id': serviceTypeId,
      'slot_id': slotId,
    };
    final note = customerNote?.trim();
    if (note != null && note.isNotEmpty) data['customer_note'] = note;

    final body = await _api.post('/bookings', data: data);
    return Booking.fromJson(asJsonMap(unwrapData(body)));
  }

  @override
  Future<List<Booking>> getMyBookings() async {
    final items = await getAllPages(_api, '/bookings/me');
    return [for (final j in items) Booking.fromJson(j)];
  }

  @override
  Future<Booking> getBooking(int id) async {
    final body = await _api.get('/bookings/$id');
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