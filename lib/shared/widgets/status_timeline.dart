import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

enum TimelineState { done, current, pending }

class TimelineStep {
  const TimelineStep(this.label, this.state, {this.time});

  final String label;
  final TimelineState state;

  /// Contoh: '12 Nov • 10.20'. Boleh kosong untuk langkah yang belum tercapai.
  final String? time;
}

/// Linimasa status pengerjaan. Daftar langkahnya dikirim dari luar,
/// jadi tidak terikat ke enum status (dibuat di Tahap 5).
class StatusTimeline extends StatelessWidget {
  const StatusTimeline({super.key, required this.steps});

  final List<TimelineStep> steps;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final s in steps) _row(context, s)],
    );
  }

  Widget _row(BuildContext context, TimelineStep step) {
    final reached = step.state != TimelineState.pending;
    final isCurrent = step.state == TimelineState.current;
    final timeText = step.time == null
        ? null
        : (isCurrent ? '${step.time} (Saat ini)' : step.time);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            reached ? Icons.check_circle : Icons.radio_button_unchecked,
            color: reached ? AppColors.primary : AppColors.border,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.label,
                  style: TextStyle(
                    fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                    color: reached ? Colors.black87 : AppColors.textMuted,
                  ),
                ),
                if (timeText != null)
                  Text(
                    timeText,
                    style: const TextStyle(
                        color: AppColors.textMuted, fontSize: 13),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}