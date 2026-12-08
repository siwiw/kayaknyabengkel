import '../../features/catalog/domain/service_type.dart';
import '../../features/vehicle/domain/history_repository.dart';
import '../../features/vehicle/domain/service_history.dart';

/// Riwayat servis palsu untuk pengembangan. Dibuang saat repository API siap.
/// Tanggalnya dihitung dari hari ini, supaya pengingat selalu bisa dicoba.
class MockHistory implements HistoryRepository {
  MockHistory() {
    _seed();
  }

  static const _latency = Duration(milliseconds: 500);

  final Map<int, List<ServiceHistory>> _byVehicle = {};

  void _seed() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    DateTime ago(int days) => today.subtract(Duration(days: days));
    DateTime ahead(int days) => today.add(Duration(days: days));

    const oli = ServiceType(id: 1, name: 'Ganti Oli');
    const ringan = ServiceType(id: 2, name: 'Servis Ringan');
    const berkala = ServiceType(id: 3, name: 'Servis Berkala');

    // Honda Beat (id 12), terbaru di atas. Kilometer saat ini di mock: 18.000,
    // jadi jadwal berikutnya: 5 hari lagi dan 2.000 km lagi (seperti di Figma).
    // Yamaha NMAX (id 13) sengaja tanpa riwayat.
    _byVehicle[12] = [
      ServiceHistory(
        id: 301,
        vehicleId: 12,
        serviceTypeId: 1,
        serviceType: oli,
        serviceDate: ago(55),
        odometerKm: 16000,
        notes: 'Oli mesin diganti, filter udara dibersihkan.',
        nextDueDate: ahead(5),
        nextDueKm: 20000,
      ),
      ServiceHistory(
        id: 302,
        vehicleId: 12,
        serviceTypeId: 2,
        serviceType: ringan,
        serviceDate: ago(115),
        odometerKm: 14000,
        notes: 'Cek rem dan rantai, setel kopling.',
        nextDueDate: ago(25),
        nextDueKm: 17000,
      ),
      ServiceHistory(
        id: 303,
        vehicleId: 12,
        serviceTypeId: 3,
        serviceType: berkala,
        serviceDate: ago(240),
        odometerKm: 11000,
        notes: 'Servis berkala: busi, aki, dan ban diperiksa.',
        nextDueDate: ago(60),
        nextDueKm: 16000,
      ),
    ];
  }

  @override
  Future<List<ServiceHistory>> getHistory(int vehicleId) async {
    await Future<void>.delayed(_latency);
    return List.unmodifiable(_byVehicle[vehicleId] ?? const <ServiceHistory>[]);
  }
}