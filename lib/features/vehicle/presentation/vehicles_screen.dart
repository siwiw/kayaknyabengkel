import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/error/error_message.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/info_card.dart';
import '../../booking/presentation/booking_providers.dart';
import '../domain/vehicle.dart';

/// Layar Kendaraan Saya: daftar kendaraan milik pelanggan (E04).
/// Ketuk kartu = ubah kendaraan. Ikon jam = riwayat servis.
class VehiclesScreen extends ConsumerWidget {
  const VehiclesScreen({super.key});

  Widget _item(BuildContext context, Vehicle v) {
    final km = v.currentKm == null
        ? null
        : '${NumberFormat.decimalPattern('id_ID').format(v.currentKm)} km';

    return InfoCard(
      onTap: () => context.push('/pelanggan/kendaraan/${v.id}/ubah'),
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.tint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              v.type == 'mobil' ? Icons.directions_car_filled : Icons.two_wheeler,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  v.brandModel ?? v.plateNumber,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(v.plateNumber),
                if (km != null)
                  Text(km, style: const TextStyle(color: AppColors.textMuted)),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Riwayat servis',
            icon: const Icon(Icons.history, color: AppColors.primaryDark),
            onPressed: () =>
                context.push('/pelanggan/kendaraan/${v.id}/riwayat'),
          ),
          const Icon(Icons.chevron_right, color: AppColors.textMuted),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(vehiclesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Kendaraan Saya')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/pelanggan/kendaraan/baru'),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Kendaraan'),
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ErrorView(
              message: errorMessage(e),
              onRetry: () => ref.invalidate(vehiclesProvider),
            ),
          ),
        ),
        data: (list) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(vehiclesProvider);
            await ref.read(vehiclesProvider.future);
          },
          child: list.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    SizedBox(height: 120),
                    Center(
                      child: Text(
                        'Belum ada kendaraan. Tambahkan kendaraan Anda.',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    ),
                  ],
                )
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
                  itemCount: list.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, i) => _item(context, list[i]),
                ),
        ),
      ),
    );
  }
}