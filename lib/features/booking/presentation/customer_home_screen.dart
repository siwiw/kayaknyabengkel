import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error/error_message.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/brand_logo.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/info_card.dart';
import '../../../shared/widgets/soft_background.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../auth/presentation/session_provider.dart';
import '../../vehicle/domain/service_reminder.dart';
import '../../vehicle/presentation/history_providers.dart';
import '../../vehicle/presentation/reminder_ui.dart';
import '../domain/booking.dart';
import 'booking_format.dart';
import 'booking_providers.dart';
import 'booking_status_ui.dart';

/// Beranda pelanggan, mengikuti desain Figma.
/// Booking aktif, pengingat servis, dan jumlah kendaraan dari repository
/// (sementara: mock). Nama pengguna dari data login.
class CustomerHomeScreen extends ConsumerWidget {
  const CustomerHomeScreen({super.key});

  static const _titleStyle = TextStyle(fontSize: 20, fontWeight: FontWeight.w700);

  Widget _activeBooking(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<Booking>> async,
  ) {
    return async.when(
      loading: () => const InfoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Booking Aktif', style: _titleStyle),
            SizedBox(height: 12),
            LinearProgressIndicator(),
          ],
        ),
      ),
      error: (e, s) => InfoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Booking Aktif', style: _titleStyle),
            ErrorView(
              message: errorMessage(e),
              onRetry: () => ref.invalidate(myBookingsProvider),
            ),
          ],
        ),
      ),
      data: (list) {
        final active = list.where((b) => !b.status.isFinal).toList();
        if (active.isEmpty) {
          return const InfoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Booking Aktif', style: _titleStyle),
                SizedBox(height: 8),
                Text(
                  'Belum ada booking aktif.',
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ],
            ),
          );
        }

        final b = active.first;
        return InfoCard(
          onTap: () => context.push('/pelanggan/detail-booking/${b.id}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Expanded(child: Text('Booking Aktif', style: _titleStyle)),
                  Icon(Icons.chevron_right, color: AppColors.textMuted),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Booking Servis',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              Text(b.code),
              const SizedBox(height: 8),
              Text(
                '${b.serviceType?.name ?? 'Servis'} - ${bookingWhenLabel(b.slot)}',
                style: const TextStyle(color: AppColors.textMuted),
              ),
              const SizedBox(height: 12),
              StatusBadge(label: b.status.label, color: b.status.color),
            ],
          ),
        );
      },
    );
  }

  Widget _reminderCard(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<ServiceReminder>> async,
  ) {
    return async.when(
      loading: () => const InfoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pengingat Servis', style: _titleStyle),
            SizedBox(height: 12),
            LinearProgressIndicator(),
          ],
        ),
      ),
      error: (e, s) => InfoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Pengingat Servis', style: _titleStyle),
            ErrorView(
              message: errorMessage(e),
              onRetry: () => ref.invalidate(remindersProvider),
            ),
          ],
        ),
      ),
      data: (list) {
        // Daftar sudah diurutkan dari yang paling mendesak.
        final top = list.where((r) => r.hasSchedule).firstOrNull;
        if (top == null) {
          return const InfoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pengingat Servis', style: _titleStyle),
                SizedBox(height: 8),
                Text(
                  'Belum ada jadwal servis berikutnya.',
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ],
            ),
          );
        }

        final v = top.vehicle;
        final name =
            v.brandModel == null ? v.plateNumber : '${v.brandModel} (${v.plateNumber})';

        return InfoCard(
          onTap: () => context.push('/pelanggan/kendaraan/${v.id}/riwayat'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Expanded(child: Text('Pengingat Servis', style: _titleStyle)),
                  Icon(Icons.chevron_right, color: AppColors.textMuted),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                name,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                top.message,
                style: TextStyle(
                  color: top.level.color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(myBookingsProvider);
    final vehicles = ref.watch(vehiclesProvider);
    final reminders = ref.watch(remindersProvider);

    final fullName = ref.watch(sessionProvider).user?.name ?? '';
    final firstName = fullName.trim().split(' ').first;
    final greeting = firstName.isEmpty ? 'Halo!' : 'Halo, $firstName!';

    final vehicleText = vehicles.when(
      data: (list) => '${list.length} Kendaraan terdaftar',
      loading: () => 'Memuat...',
      error: (e, s) => 'Gagal memuat kendaraan',
    );

    return SoftBackground(
      child: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(vehiclesProvider);
            ref.invalidate(remindersProvider);
            ref.invalidate(myBookingsProvider);
            await ref.read(myBookingsProvider.future);
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              const BrandLogo(iconSize: 32),
              const SizedBox(height: 28),
              Text(
                greeting,
                style: const TextStyle(
                  fontFamily: 'serif',
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 14),
              _activeBooking(context, ref, bookings),
              const SizedBox(height: 16),
              _reminderCard(context, ref, reminders),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => context.push('/pelanggan/baru-booking'),
                child: const Text('+ Booking Servis Baru'),
              ),
              const SizedBox(height: 20),
              InfoCard(
                onTap: () => context.push('/pelanggan/kendaraan'),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Kendaraan Saya', style: _titleStyle),
                          const SizedBox(height: 6),
                          Text(vehicleText),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppColors.textMuted),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}