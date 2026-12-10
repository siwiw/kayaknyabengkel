import '../../../core/network/dio_client.dart';
import '../../../core/network/json_utils.dart';
import '../../../core/network/paging.dart';
import '../domain/daily_report.dart';
import '../domain/report_repository.dart';

/// Rekap harian lewat API Laravel (E17).
class ApiReportRepository implements ReportRepository {
  ApiReportRepository(this._api);

  final ApiClient _api;

  @override
  Future<DailyReport> getDailyReport(DateTime date) async {
    final body = await _api.get(
      '/reports/daily',
      query: {'date': dateParam(date)},
    );
    return DailyReport.fromJson(asJsonMap(unwrapData(body)));
  }
}