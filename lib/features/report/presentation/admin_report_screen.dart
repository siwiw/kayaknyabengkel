import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/error/error_message.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/info_card.dart';
import '../../booking/domain/booking_status.dart';
import '../../booking/presentation/booking_status_ui.dart';
import '../domain/daily_report.dart';
import 'report_providers.dart';

/// Tab Rekap admin (A3): rekap servis harian (E17, KF-12).
class AdminReportScreen extends ConsumerWidget {
  const AdminReportScreen({super.key});

  static DateTime _today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  Future<void> _pickDate(
    WidgetRef ref,
    BuildContext context,
    DateTime current,
  ) async {
    final today = _today();
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: today.subtract(const Duration(days: 365)),
      lastDate: today,
    );
    if (picked != null) {
      ref.read(reportDateProvider.notifier).setDate(picked);
    }
  }

  Widget _dateBar(BuildContext context, WidgetRef ref, DateTime date) {
    final today = _today();
    final canGoBack =
        date.isAfter(today.subtract(const Duration(days: 365)));
    final canGoForward = date.isBefore(today);
    final notifier = ref.read(reportDateProvider.notifier);
    final isToday = date == today;
    final label = DateFormat('EEEE, d MMM yyyy', 'id_ID').format(date);

    return Row(
      children: [
        IconButton(
          tooltip: 'Hari sebelumnya',
          onPressed: canGoBack
              ? () => notifier
                  .setDate(DateTime(date.year, date.month, date.day - 1))
              : null,
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _pickDate(ref, context, date),
            icon: const Icon(Icons.calendar_today_outlined, size: 18),
            label: Text(isToday ? '$label (hari ini)' : label),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(44),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Hari berikutnya',
          onPressed: canGoForward
              ? () => notifier
                  .setDate(DateTime(date.year, date.month, date.day + 1))
              : null,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }

  Widget _stat(String label, int value, Color color) {
    return Expanded(
      child: InfoCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$value',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _barRow(String label, int count, int total, Color color) {
    final ratio = total == 0 ? 0.0 : count / total;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
              Text(
                '$count',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              color: color,
              backgroundColor: AppColors.tint,
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title, List<Widget> rows) {
    return InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          ...rows,
        ],
      ),
    );
  }

  Widget _content(WidgetRef ref, DailyReport r) {
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(dailyReportProvider);
        await ref.read(dailyReportProvider.future);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          if (r.total == 0)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 64),
              child: Center(
                child: Text(
                  'Belum ada booking pada tanggal ini.',
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ),
            )
          else ...[
            Row(
              children: [
                _stat('Total booking', r.total, AppColors.primaryDark),
                const SizedBox(width: 12),
                _stat('Selesai', r.completed, AppColors.success),
                const SizedBox(width: 12),
                _stat('Dibatalkan', r.cancelled, AppColors.danger),
              ],
            ),
            const SizedBox(height: 16),
            _section('Per Status', [
              for (final s in BookingStatus.values)
                if (r.countOf(s) > 0) _barRow(s.label, r.countOf(s), r.total, s.color),
            ]),
            const SizedBox(height: 16),
            _section('Per Jenis Servis', [
              for (final s in r.byService)
                _barRow(s.name, s.count, r.total, AppColors.primary),
            ]),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(reportDateProvider);
    final async = ref.watch(dailyReportProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Rekap Servis')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: _dateBar(context, ref, date),
          ),
          Expanded(
            child: async.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: ErrorView(
                    message: errorMessage(e),
                    onRetry: () => ref.invalidate(dailyReportProvider),
                  ),
                ),
              ),
              data: (r) => _content(ref, r),
            ),
          ),
        ],
      ),
    );
  }
}