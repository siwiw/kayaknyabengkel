import 'package:flutter_test/flutter_test.dart';
import 'package:kayaknya_bengkel/core/error/app_exception.dart';
import 'package:kayaknya_bengkel/core/mock/mock_backend.dart';
import 'package:kayaknya_bengkel/features/vehicle/domain/vehicle_input.dart';

void main() {
  test('kendaraan baru tersimpan dengan plat huruf besar', () async {
    final backend = MockBackend();

    final v = await backend.createVehicle(
      const VehicleInput(
        plateNumber: 'ab 9999 xy',
        type: 'motor',
        brandModel: 'Honda Vario',
        year: 2020,
        currentKm: 5000,
      ),
    );

    expect(v.plateNumber, 'AB 9999 XY');
    final list = await backend.getVehicles();
    expect(list.length, 3);
    expect(list.last.id, v.id);
  });

  test('nomor polisi kembar ditolak 422', () async {
    final backend = MockBackend();

    await expectLater(
      backend.createVehicle(
        const VehicleInput(
          plateNumber: 'aa1234iq',
          type: 'motor',
          brandModel: 'Honda Beat',
        ),
      ),
      throwsA(
        isA<AppException>()
            .having((e) => e.type, 'type', ErrorType.validation)
            .having(
              (e) => e.fieldErrors.containsKey('plate_number'),
              'plate_number',
              isTrue,
            ),
      ),
    );
  });

  test('data kosong ditolak 422 dengan galat per kolom', () async {
    final backend = MockBackend();

    await expectLater(
      backend.createVehicle(
        const VehicleInput(plateNumber: '', type: 'motor', brandModel: ''),
      ),
      throwsA(
        isA<AppException>().having(
          (e) => e.fieldErrors.keys.toSet(),
          'kolom galat',
          {'plate_number', 'brand_model'},
        ),
      ),
    );
  });

  test('ubah kendaraan: plat sendiri boleh dipakai ulang', () async {
    final backend = MockBackend();

    final v = await backend.updateVehicle(
      12,
      const VehicleInput(
        plateNumber: 'AA 1234 IQ',
        type: 'motor',
        brandModel: 'Honda Beat Street',
        currentKm: 18500,
      ),
    );

    expect(v.brandModel, 'Honda Beat Street');
    expect(v.currentKm, 18500);
    final list = await backend.getVehicles();
    expect(list.length, 2);
  });

  test('ubah kendaraan yang tidak ada: 404', () async {
    final backend = MockBackend();

    await expectLater(
      backend.updateVehicle(
        999,
        const VehicleInput(
          plateNumber: 'B 1 A',
          type: 'motor',
          brandModel: 'X',
        ),
      ),
      throwsA(
        isA<AppException>().having((e) => e.type, 'type', ErrorType.notFound),
      ),
    );
  });
}