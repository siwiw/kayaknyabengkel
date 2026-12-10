import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kayaknya_bengkel/features/vehicle/domain/api_vehicle_repository.dart';

import '../../features/auth/data/api_auth_repository.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/booking/data/api_booking_repository.dart';
import '../../features/booking/data/api_staff_repository.dart';
import '../../features/booking/domain/booking_repository.dart';
import '../../features/booking/domain/staff_repository.dart';
import '../../features/catalog/data/api_catalog_repository.dart';
import '../../features/catalog/domain/catalog_repository.dart';
import '../../features/notification/data/api_notification_repository.dart';
import '../../features/notification/domain/notification_repository.dart';
import '../../features/report/data/api_report_repository.dart';
import '../../features/report/domain/report_repository.dart';
import '../../features/slot/data/api_slot_admin_repository.dart';
import '../../features/slot/data/api_slot_repository.dart';
import '../../features/slot/domain/slot_admin_repository.dart';
import '../../features/slot/domain/slot_repository.dart';
import '../../features/vehicle/data/api_history_repository.dart';
import '../../features/vehicle/data/api_vehicle_repository.dart';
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
/// USE_MOCK=true (bawaan): data contoh. USE_MOCK=false: API Laravel.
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

final vehicleRepositoryProvider = Provider<VehicleRepository>((ref) {
  if (Env.useMock) return ref.watch(mockBackendProvider);
  return ApiVehicleRepository(ref.watch(apiClientProvider));
});

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  if (Env.useMock) return ref.watch(mockBackendProvider);
  return ApiCatalogRepository(ref.watch(apiClientProvider));
});

final slotRepositoryProvider = Provider<SlotRepository>((ref) {
  if (Env.useMock) return ref.watch(mockBackendProvider);
  return ApiSlotRepository(ref.watch(apiClientProvider));
});

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  if (Env.useMock) return ref.watch(mockBackendProvider);
  return ApiBookingRepository(ref.watch(apiClientProvider));
});

final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  if (Env.useMock) return ref.watch(mockHistoryProvider);
  return ApiHistoryRepository(ref.watch(apiClientProvider));
});

final staffRepositoryProvider = Provider<StaffRepository>((ref) {
  if (Env.useMock) return ref.watch(mockStaffProvider);
  return ApiStaffRepository(ref.watch(apiClientProvider));
});

final slotAdminRepositoryProvider = Provider<SlotAdminRepository>((ref) {
  if (Env.useMock) return ref.watch(mockSlotsProvider);
  return ApiSlotAdminRepository(ref.watch(apiClientProvider));
});

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  if (Env.useMock) return ref.watch(mockReportProvider);
  return ApiReportRepository(ref.watch(apiClientProvider));
});

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  if (Env.useMock) return ref.watch(mockNotificationsProvider);
  return ApiNotificationRepository(ref.watch(apiClientProvider));
});