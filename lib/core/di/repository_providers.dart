import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/data/api_auth_repository.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/booking/domain/booking_repository.dart';
import '../../features/booking/domain/staff_repository.dart';
import '../../features/catalog/domain/catalog_repository.dart';
import '../../features/notification/domain/notification_repository.dart';
import '../../features/report/domain/report_repository.dart';
import '../../features/slot/domain/slot_admin_repository.dart';
import '../../features/slot/domain/slot_repository.dart';
import '../../features/vehicle/domain/history_repository.dart';
import '../../features/vehicle/domain/vehicle_repository.dart';
import '../config/env.dart';
import '../mock/mock_auth.dart';
import '../mock/mock_backend.dart';
import '../mock/mock_history.dart';
import '../mock/mock_notifications.dart';
import '../mock/mock_report.dart';
import '../mock/mock_slots.dart';
import '../mock/mock_staff.dart';
import '../network/dio_client.dart';

/// SATU-SATUNYA tempat memilih sumber data.
/// Repository yang sudah punya versi API memilih lewat [Env.useMock].
/// Yang belum, masih memakai mock.
final mockBackendProvider = Provider<MockBackend>((ref) => MockBackend());

final mockHistoryProvider = Provider<MockHistory>((ref) => MockHistory());

final mockStaffProvider = Provider<MockStaff>((ref) => MockStaff());

final mockSlotsProvider = Provider<MockSlots>((ref) => MockSlots());

final mockAuthProvider = Provider<MockAuth>((ref) => MockAuth());

final mockNotificationsProvider =
    Provider<MockNotifications>((ref) => MockNotifications());

final mockReportProvider = Provider<MockReport>(
  (ref) => MockReport(ref.watch(mockStaffProvider)),
);

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (Env.useMock) return ref.watch(mockAuthProvider);
  return ApiAuthRepository(ref.watch(apiClientProvider));
});

final vehicleRepositoryProvider = Provider<VehicleRepository>(
  (ref) => ref.watch(mockBackendProvider),
);

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => ref.watch(mockBackendProvider),
);

final slotRepositoryProvider = Provider<SlotRepository>(
  (ref) => ref.watch(mockBackendProvider),
);

final bookingRepositoryProvider = Provider<BookingRepository>(
  (ref) => ref.watch(mockBackendProvider),
);

final historyRepositoryProvider = Provider<HistoryRepository>(
  (ref) => ref.watch(mockHistoryProvider),
);

final staffRepositoryProvider = Provider<StaffRepository>(
  (ref) => ref.watch(mockStaffProvider),
);

final slotAdminRepositoryProvider = Provider<SlotAdminRepository>(
  (ref) => ref.watch(mockSlotsProvider),
);

final reportRepositoryProvider = Provider<ReportRepository>(
  (ref) => ref.watch(mockReportProvider),
);

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => ref.watch(mockNotificationsProvider),
);