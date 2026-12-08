import 'service_history.dart';

abstract class HistoryRepository {
  /// E16: riwayat servis satu kendaraan milik pelanggan, terbaru di atas.
  Future<List<ServiceHistory>> getHistory(int vehicleId);
}