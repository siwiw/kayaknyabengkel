import '../../../core/network/dio_client.dart';
import '../../../core/network/json_utils.dart';
import '../domain/booking.dart';
import '../domain/booking_repository.dart';

/// Booking pelanggan lewat API Laravel (E11, E12, E14).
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
    final body = await _api.post(
      '/bookings',
      data: {
        'vehicle_id': vehicleId,
        'service_id': serviceTypeId,
        'slot_id': slotId,
        if (customerNote != null && customerNote.isNotEmpty)
          'customer_note': customerNote,
      },
    );
    return Booking.fromJson(asJsonMap(unwrapData(body)));
  }

  @override
  Future<List<Booking>> getMyBookings() async {
    final body = await _api.get('/bookings/me');
    final data = unwrapData(body) as List;
    return data.map((e) => Booking.fromJson(asJsonMap(e))).toList();
  }

  @override
  Future<Booking> getBooking(int id) async {
    final body = await _api.get('/bookings/$id');
    return Booking.fromJson(asJsonMap(unwrapData(body)));
  }

  @override
  Future<Booking> cancelBooking(int id, {String? reason}) async {
    final body = await _api.patch(
      '/bookings/$id/cancel',
      data: {
        if (reason != null && reason.isNotEmpty) 'cancel_reason': reason,
      },
    );
    return Booking.fromJson(asJsonMap(unwrapData(body)));
  }
}