import '../../auth/domain/user_role.dart';

/// Status booking, mengikuti Tabel 15 (Bagian 8.3).
enum BookingStatus {
  dibooking('dibooking', 'Dibooking'),
  diterima('diterima', 'Diterima'),
  diperiksa('diperiksa', 'Diperiksa'),
  menungguPersetujuan('menunggu_persetujuan', 'Menunggu persetujuan'),
  dikerjakan('dikerjakan', 'Dikerjakan'),
  selesai('selesai', 'Selesai'),
  diambil('diambil', 'Diambil'),
  dibatalkan('dibatalkan', 'Dibatalkan');

  const BookingStatus(this.apiValue, this.label);

  /// Nilai yang dikirim dan diterima API.
  final String apiValue;

  /// Teks untuk pengguna.
  final String label;

  static BookingStatus fromApi(String value) {
    for (final s in BookingStatus.values) {
      if (s.apiValue == value) return s;
    }
    throw FormatException('Status booking tidak dikenal: $value');
  }

  bool get isFinal =>
      this == BookingStatus.diambil || this == BookingStatus.dibatalkan;

  /// Pelanggan hanya boleh membatalkan saat masih "dibooking" (Bagian 8.2).
  /// Batas 2 jam sebelum slot dicek server.
  bool get canCustomerCancel => this == BookingStatus.dibooking;

  /// Status yang boleh dipilih berikutnya oleh [role] (tanpa pembatalan,
  /// yang punya endpoint sendiri). Pelanggan tidak boleh mengubah status.
  List<BookingStatus> nextFor(UserRole role) {
    switch (role) {
      case UserRole.pelanggan:
        return const [];
      case UserRole.admin:
        return _next[this] ?? const [];
      case UserRole.mekanik:
        // Mekanik hanya mengerjakan setelah "diterima" sampai "selesai".
        if (this == BookingStatus.dibooking || this == BookingStatus.selesai) {
          return const [];
        }
        return _next[this] ?? const [];
    }
  }

  static const Map<BookingStatus, List<BookingStatus>> _next = {
    BookingStatus.dibooking: [BookingStatus.diterima],
    BookingStatus.diterima: [BookingStatus.diperiksa],
    BookingStatus.diperiksa: [
      BookingStatus.menungguPersetujuan,
      BookingStatus.dikerjakan,
    ],
    BookingStatus.menungguPersetujuan: [BookingStatus.dikerjakan],
    BookingStatus.dikerjakan: [BookingStatus.selesai],
    BookingStatus.selesai: [BookingStatus.diambil],
  };
}