import '../../../core/network/json_utils.dart';

/// Dinamai AppNotification supaya tidak bentrok dengan kelas
/// Notification bawaan Flutter.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    this.bookingId,
    this.type,
    this.sentAt,
    this.readAt,
  });

  final int id;
  final String title;
  final String body;
  final int? bookingId;
  final String? type;
  final DateTime? sentAt;
  final DateTime? readAt;

  bool get isRead => readAt != null;

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: asInt(json['id']),
        title: json['title'] as String,
        body: json['body'] as String,
        bookingId: asIntOrNull(json['booking_id']),
        type: json['type'] as String?,
        sentAt: asDateOrNull(json['sent_at']),
        readAt: asDateOrNull(json['read_at']),
      );
}