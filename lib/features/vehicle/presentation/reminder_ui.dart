import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../domain/service_reminder.dart';

/// Warna dan label lencana pengingat.
extension ReminderLevelUi on ReminderLevel {
  Color get color => switch (this) {
        ReminderLevel.none => AppColors.textMuted,
        ReminderLevel.ok => AppColors.success,
        ReminderLevel.soon => AppColors.warning,
        ReminderLevel.overdue => AppColors.danger,
      };

  String get label => switch (this) {
        ReminderLevel.none => 'Belum ada jadwal',
        ReminderLevel.ok => 'Terjadwal',
        ReminderLevel.soon => 'Segera',
        ReminderLevel.overdue => 'Terlambat',
      };
}