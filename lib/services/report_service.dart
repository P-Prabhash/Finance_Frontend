import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../config/api_endpoints.dart';
import '../core/network/api_client.dart';

class ReportService {
  final ApiClient _apiClient = ApiClient();

  Future<Map<String, dynamic>> getReportSummaryData({
    String reportType = 'monthly_summary',
    int? month,
    int? year,
    String? startDate,
    String? endDate,
  }) async {
    final queryParams = <String, dynamic>{
      'report_type': reportType,
    };
    if (month != null) queryParams['month'] = month;
    if (year != null) queryParams['year'] = year;
    if (startDate != null && startDate.isNotEmpty) queryParams['start_date'] = startDate;
    if (endDate != null && endDate.isNotEmpty) queryParams['end_date'] = endDate;

    final response = await _apiClient.get(
      ApiEndpoints.monthlyReport,
      queryParameters: queryParams,
    );
    return response['data'] ?? {};
  }

  Future<Uint8List> downloadPdfReport({
    String reportType = 'monthly_summary',
    int? month,
    int? year,
    String? startDate,
    String? endDate,
  }) async {
    final queryParams = <String, dynamic>{
      'report_type': reportType,
    };
    if (month != null) queryParams['month'] = month;
    if (year != null) queryParams['year'] = year;
    if (startDate != null && startDate.isNotEmpty) queryParams['start_date'] = startDate;
    if (endDate != null && endDate.isNotEmpty) queryParams['end_date'] = endDate;

    final response = await _apiClient.get(
      ApiEndpoints.downloadPdfReport,
      queryParameters: queryParams,
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(response as List<int>);
  }
}
