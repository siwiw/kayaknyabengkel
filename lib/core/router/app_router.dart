import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/profile_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/session_provider.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/booking/presentation/admin_today_screen.dart';
import '../../features/booking/presentation/booking_detail_screen.dart';
import '../../features/booking/presentation/customer_home_screen.dart';
import '../../features/booking/presentation/mechanic_booking_detail_screen.dart';
import '../../features/booking/presentation/mechanic_tasks_screen.dart';
import '../../features/booking/presentation/my_bookings_screen.dart';
import '../../features/booking/presentation/new_booking_screen.dart';
import '../../features/notification/presentation/notifications_screen.dart';
import '../../features/report/presentation/admin_report_screen.dart';
import '../../features/slot/presentation/admin_slots_screen.dart';
import '../../features/vehicle/presentation/vehicle_form_screen.dart';
import '../../features/vehicle/presentation/vehicle_history_screen.dart';
import '../../features/vehicle/presentation/vehicles_screen.dart';
import '../../shared/widgets/placeholder_screen.dart';
import '../../shared/widgets/role_shell.dart';

const _pelangganTabs = [
  NavTab('/pelanggan/beranda', 'Beranda', Icons.home_outlined),
  NavTab('/pelanggan/booking', 'Booking', Icons.event_available_outlined),
  NavTab('/pelanggan/notifikasi', 'Notifikasi', Icons.notifications_outlined),
  NavTab('/pelanggan/profil', 'Profil', Icons.person_outline),
];

const _adminTabs = [
  NavTab('/admin/hari-ini', 'Booking', Icons.event_available_outlined),
  NavTab('/admin/slot', 'Slot', Icons.schedule_outlined),
  NavTab('/admin/rekap', 'Rekap', Icons.assessment_outlined),
  NavTab('/admin/profil', 'Profil', Icons.person_outline),
];

const _mekanikTabs = [
  NavTab('/mekanik/tugas', 'Tugas', Icons.build_outlined),
  NavTab('/mekanik/profil', 'Profil', Icons.person_outline),
];

StatefulShellRoute _roleShell(List<NavTab> tabs) {
  return StatefulShellRoute.indexedStack(
    builder: (context, state, shell) =>
        RoleShell(navigationShell: shell, tabs: tabs),
    branches: [
      for (final t in tabs)
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: t.path,
              builder: (context, state) {
                if (t.path.endsWith('/profil')) return const ProfileScreen();
                if (t.path == '/pelanggan/beranda') {
                  return const CustomerHomeScreen();
                }
                if (t.path == '/pelanggan/booking') {
                  return const MyBookingsScreen();
                }
                if (t.path == '/pelanggan/notifikasi') {
                  return const NotificationsScreen();
                }
                if (t.path == '/mekanik/tugas') {
                  return const MechanicTasksScreen();
                }
                if (t.path == '/admin/hari-ini') {
                  return const AdminTodayScreen();
                }
                if (t.path == '/admin/slot') {
                  return const AdminSlotsScreen();
                }
                if (t.path == '/admin/rekap') {
                  return const AdminReportScreen();
                }
                return PlaceholderScreen(title: t.label);
              },
            ),
          ],
        ),
    ],
  );
}

final appRouterProvider = Provider<GoRouter>((ref) {
  // Memberi tahu router untuk mengecek ulang redirect saat sesi berubah.
  final refresh = ValueNotifier<int>(0);
  ref.listen<SessionState>(sessionProvider, (previous, next) => refresh.value++);
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final session = ref.read(sessionProvider);
      final location = state.matchedLocation;

      // Sesi tersimpan sedang diperiksa: tahan di Splash.
      if (session.status == SessionStatus.restoring) {
        return location == '/splash' ? null : '/splash';
      }

      final role = session.role;

      // Belum login: hanya boleh di layar Login dan Daftar.
      if (role == null) {
        if (location == '/login' || location == '/daftar') return null;
        return '/login';
      }

      // Sudah login: tidak perlu di Splash, Login, atau Daftar, dan tidak
      // boleh masuk area peran lain.
      if (location == '/splash' ||
          location == '/login' ||
          location == '/daftar' ||
          location == '/') {
        return role.homePath;
      }
      if (!location.startsWith('/${role.name}')) {
        return role.homePath;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/daftar',
        builder: (context, state) => const RegisterScreen(),
      ),
      // Layar pelanggan di luar bottom nav (dibuka dengan push, ada panah kembali).
      GoRoute(
        path: '/pelanggan/baru-booking',
        builder: (context, state) => const NewBookingScreen(),
      ),
      GoRoute(
        path: '/pelanggan/detail-booking/:id',
        builder: (context, state) => BookingDetailScreen(
          bookingId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: '/pelanggan/kendaraan',
        builder: (context, state) => const VehiclesScreen(),
      ),
      GoRoute(
        path: '/pelanggan/kendaraan/baru',
        builder: (context, state) => const VehicleFormScreen(),
      ),
      GoRoute(
        path: '/pelanggan/kendaraan/:id/ubah',
        builder: (context, state) => VehicleFormScreen(
          vehicleId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: '/pelanggan/kendaraan/:id/riwayat',
        builder: (context, state) => VehicleHistoryScreen(
          vehicleId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      // Layar mekanik di luar bottom nav.
      GoRoute(
        path: '/mekanik/booking/:id',
        builder: (context, state) => MechanicBookingDetailScreen(
          bookingId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      // Layar admin di luar bottom nav. Detail memakai layar yang sama
      // dengan mekanik.
      GoRoute(
        path: '/admin/booking/:id',
        builder: (context, state) => MechanicBookingDetailScreen(
          bookingId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      _roleShell(_pelangganTabs),
      _roleShell(_adminTabs),
      _roleShell(_mekanikTabs),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});