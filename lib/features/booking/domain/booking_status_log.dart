import '../../../core/network/json_utils.dart';
import 'booking_status.dart';

/// Satu catatan perubahan status (tabel booking_status_logs).
class BookingStatusLog {
  const BookingStatusLog({required this.status, this.createdAt, this.note});

  final BookingStatus status;
  final DateTime? createdAt;
  final String? note;

  factory BookingStatusLog.fromJson(Map<String, dynamic> json) =>
      BookingStatusLog(
        status: BookingStatus.fromApi(json['status'] as String),
        createdAt: asDateOrNull(json['created_at']),
        note: json['note'] as String?,
      );
}