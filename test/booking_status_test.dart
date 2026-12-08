import 'package:flutter_test/flutter_test.dart';
import 'package:kayaknya_bengkel/features/auth/domain/user_role.dart';
import 'package:kayaknya_bengkel/features/booking/domain/booking_status.dart';

void main() {
  test('nilai API dikenali, nilai asing ditolak', () {
    expect(BookingStatus.fromApi('menunggu_persetujuan'),
        BookingStatus.menungguPersetujuan);
    expect(() => BookingStatus.fromApi('ngawur'), throwsFormatException);
  });

  test('pelanggan tidak boleh mengubah status', () {
    for (final s in BookingStatus.values) {
      expect(s.nextFor(UserRole.pelanggan), isEmpty);
    }
  });

  test('mekanik tidak bisa menerima booking atau menyerahkan kendaraan', () {
    expect(BookingStatus.dibooking.nextFor(UserRole.mekanik), isEmpty);
    expect(BookingStatus.selesai.nextFor(UserRole.mekanik), isEmpty);
    expect(BookingStatus.dikerjakan.nextFor(UserRole.mekanik),
        [BookingStatus.selesai]);
  });

  test('admin boleh semua transisi pada Tabel 15', () {
    expect(BookingStatus.dibooking.nextFor(UserRole.admin),
        [BookingStatus.diterima]);
    expect(BookingStatus.selesai.nextFor(UserRole.admin),
        [BookingStatus.diambil]);
    expect(BookingStatus.diperiksa.nextFor(UserRole.admin), [
      BookingStatus.menungguPersetujuan,
      BookingStatus.dikerjakan,
    ]);
  });

  test('pelanggan hanya boleh membatalkan saat dibooking', () {
    expect(BookingStatus.dibooking.canCustomerCancel, isTrue);
    expect(BookingStatus.diterima.canCustomerCancel, isFalse);
  });
}