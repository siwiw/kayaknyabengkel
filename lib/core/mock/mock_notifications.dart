import '../../features/notification/domain/app_notification.dart';
import '../../features/notification/domain/notification_repository.dart';
import '../error/app_exception.dart';

/// Notifikasi palsu untuk pengembangan. Dibuang saat repository API siap.
class MockNotifications implements NotificationRepository {
  MockNotifications() {
    _seed();
  }

  static const _latency = Duration(milliseconds: 500);

  final List<AppNotification> _items = [];

  void _seed() {
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1);

    _items.addAll([
      AppNotification(
        id: 1,
        title: 'Kendaraan sedang dikerjakan',
        body: 'Honda Beat (AA 1234 IQ) sedang dikerjakan oleh mekanik.',
        type: 'status',
        bookingId: 1,
        sentAt: now.subtract(const Duration(minutes: 20)),
      ),
      AppNotification(
        id: 2,
        title: 'Booking diterima',
        body: 'Booking Ganti Oli Anda sudah diterima. Silakan datang sesuai jadwal.',
        type: 'status',
        bookingId: 1,
        sentAt: now.subtract(const Duration(minutes: 90)),
      ),
      AppNotification(
        id: 3,
        title: 'Waktunya servis berkala',
        body: 'Ganti Oli Honda Beat dalam 5 hari / 2.000 km lagi.',
        type: 'reminder',
        sentAt: DateTime(yesterday.year, yesterday.month, yesterday.day, 17, 0),
      ),
      AppNotification(
        id: 4,
        title: 'Booking berhasil dibuat',
        body: 'Booking Ganti Oli Anda berhasil dibuat dengan status Dibooking.',
        type: 'status',
        bookingId: 1,
        sentAt: now.subtract(const Duration(hours: 3)),
        readAt: now.subtract(const Duration(hours: 2, minutes: 50)),
      ),
    ]);
  }

  AppNotification _asRead(AppNotification n) => AppNotification(
        id: n.id,
        title: n.title,
        body: n.body,
        bookingId: n.bookingId,
        type: n.type,
        sentAt: n.sentAt,
        readAt: DateTime.now(),
      );

  @override
  Future<List<AppNotification>> getNotifications() async {
    await Future<void>.delayed(_latency);

    final list = [..._items]..sort((a, b) {
        final da = a.sentAt;
        final db = b.sentAt;
        if (da == null && db == null) return 0;
        if (da == null) return 1;
        if (db == null) return -1;
        return db.compareTo(da);
      });
    return list;
  }

  @override
  Future<void> markRead(int id) async {
    await Future<void>.delayed(_latency);

    final index = _items.indexWhere((n) => n.id == id);
    if (index < 0) {
      throw AppException(
        type: ErrorType.notFound,
        message: 'Notifikasi tidak ditemukan',
        statusCode: 404,
      );
    }
    if (!_items[index].isRead) _items[index] = _asRead(_items[index]);
  }

  @override
  Future<void> markAllRead() async {
    await Future<void>.delayed(_latency);

    for (var i = 0; i < _items.length; i++) {
      if (!_items[i].isRead) _items[i] = _asRead(_items[i]);
    }
  }
}