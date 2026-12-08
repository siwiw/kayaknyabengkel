import 'daily_report.dart';

abstract class ReportRepository {
  /// E17: rekap servis pada [date]. Khusus admin.
  Future<DailyReport> getDailyReport(DateTime date);
}