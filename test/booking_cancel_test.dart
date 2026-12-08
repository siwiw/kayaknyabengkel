import 'package:flutter_test/flutter_test.dart';
import 'package:kayaknya_bengkel/core/error/app_exception.dart';
import 'package:kayaknya_bengkel/core/mock/mock_backend.dart';
import 'package:kayaknya_bengkel/features/booking/domain/booking_status.dart';

void main() {
  final future = DateTime.now().add(const Duration(days: 10));

  test('booking baru muncul paling atas di daftar booking saya', () async {
    final backend = MockBackend();
    final slots = await backend.getSlots(date: future, serviceId: 1);

    final created = await backend.createBooking(
      vehicleId: 12,
      serviceTypeId: 1,
      slotId: slots[0].id,
    );
    final list = await backend.getMyBookings();

    expect(list.first.id, created.id);
    expect(list.any((b) => b.status == BookingStatus.dikerjakan), isTrue);
  });

  test('booking baru bisa dibatalkan dan kuota slot kembali', () async {
    final backend = MockBackend();
    final before = await backend.getSlots(date: future, serviceId: 1);
    final created = await backend.createBooking(
      vehicleId: 12,
      serviceTypeId: 1,
      slotId: before[0].id,
    );

    final during = await backend.getSlots(date: future, serviceId: 1);
    expect(during[0].remainingUnits, before[0].remainingUnits - 1);

    final cancelled = await backend.cancelBooking(created.id);
    expect(cancelled.status, BookingStatus.dibatalkan);
    expect(cancelled.statusLogs.last.status, BookingStatus.dibatalkan);

    final after = await backend.getSlots(date: future, serviceId: 1);
    expect(after[0].remainingUnits, before[0].remainingUnits);
  });

  test('booking yang sedang dikerjakan tidak bisa dibatalkan (409)', () async {
    final backend = MockBackend();
    final list = await backend.getMyBookings();
    final active = list.firstWhere((b) => b.status == BookingStatus.dikerjakan);

    await expectLater(
      backend.cancelBooking(active.id),
      throwsA(
        isA<AppException>().having((e) => e.type, 'type', ErrorType.conflict),
      ),
    );
  });

  test('membatalkan booking yang tidak ada: 404', () async {
    final backend = MockBackend();

    await expectLater(
      backend.cancelBooking(99999),
      throwsA(
        isA<AppException>().having((e) => e.type, 'type', ErrorType.notFound),
      ),
    );
  });
}