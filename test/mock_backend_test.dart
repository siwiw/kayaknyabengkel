import 'package:flutter_test/flutter_test.dart';
import 'package:kayaknya_bengkel/core/error/app_exception.dart';
import 'package:kayaknya_bengkel/core/mock/mock_backend.dart';
import 'package:kayaknya_bengkel/features/booking/domain/booking_status.dart';

void main() {
  final day = DateTime(2026, 11, 12);

  test('sisa kuota slot sesuai desain: 2, 1, penuh, 3', () async {
    final backend = MockBackend();
    final slots = await backend.getSlots(date: day, serviceId: 1);

    expect(slots.map((s) => s.remainingUnits).toList(), [2, 1, 0, 3]);
    expect(slots[2].isFull, isTrue);
  });

  test('booking slot terakhir berhasil, lalu booking berikutnya 409', () async {
    final backend = MockBackend();
    final slots = await backend.getSlots(date: day, serviceId: 1);
    final last = slots[1];

    final booking = await backend.createBooking(
      vehicleId: 12,
      serviceTypeId: 1,
      slotId: last.id,
    );
    expect(booking.code, startsWith('BK-20261112-'));
    expect(booking.status, BookingStatus.dibooking);

    await expectLater(
      backend.createBooking(vehicleId: 12, serviceTypeId: 1, slotId: last.id),
      throwsA(
        isA<AppException>().having((e) => e.type, 'type', ErrorType.conflict),
      ),
    );
  });

  test('percobaan pertama slot 13.00 direbut orang lain, slot jadi penuh',
      () async {
    final backend = MockBackend();
    final slots = await backend.getSlots(date: day, serviceId: 1);

    await expectLater(
      backend.createBooking(
        vehicleId: 12,
        serviceTypeId: 1,
        slotId: slots[3].id,
      ),
      throwsA(
        isA<AppException>().having((e) => e.type, 'type', ErrorType.conflict),
      ),
    );

    final after = await backend.getSlots(date: day, serviceId: 1);
    expect(after[3].isFull, isTrue);
  });

  test('kendaraan tidak dikenal ditolak 422', () async {
    final backend = MockBackend();
    final slots = await backend.getSlots(date: day, serviceId: 1);

    await expectLater(
      backend.createBooking(
        vehicleId: 999,
        serviceTypeId: 1,
        slotId: slots[0].id,
      ),
      throwsA(
        isA<AppException>().having((e) => e.type, 'type', ErrorType.validation),
      ),
    );
  });
}