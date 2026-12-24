import '../config/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../models/dashboard_model.dart';
import '../models/transaction_model.dart';

class DashboardService {
  final ApiClient _apiClient = ApiClient();

  Map<String, dynamic> _toMap(dynamic item) {
    if (item is Map<String, dynamic>) return item;
    if (item is Map) return item.cast<String, dynamic>();
    throw FormatException('Expected Map structure, got ${item.runtimeType}');
  }

  Future<DashboardModel> getSummary({int? month, int? year}) async {
    final queryParams = <String, dynamic>{};
    if (month != null) queryParams['month'] = month;
    if (year != null) queryParams['year'] = year;

    final response = await _apiClient.get(
      ApiEndpoints.dashboardSummary,
      queryParameters: queryParams,
    );

    final rawData = response is Map ? (response['data'] ?? response) : response;
    if (rawData is Map) {
      return DashboardModel.fromJson(_toMap(rawData));
    }
    throw const FormatException('Dashboard response payload is invalid');
  }

  Future<List<TransactionModel>> getRecentTransactions({int limit = 10}) async {
    final response = await _apiClient.get(
      ApiEndpoints.dashboardRecentTransactions,
      queryParameters: {'limit': limit},
    );

    final rawData = response is Map ? response['data'] : null;
    final list = rawData is Map ? (rawData['transactions'] ?? rawData['recent_transactions']) : rawData;
    if (list is List) {
      return list
          .where((item) => item != null)
          .map((item) => TransactionModel.fromJson(_toMap(item)))
          .toList();
    }
    return [];
  }

  Future<Map<String, dynamic>> getBudgetStatus({int? month, int? year}) async {
    final queryParams = <String, dynamic>{};
    if (month != null) queryParams['month'] = month;
    if (year != null) queryParams['year'] = year;

    final response = await _apiClient.get(
      ApiEndpoints.dashboardBudgetStatus,
      queryParameters: queryParams,
    );
    return response['data'] is Map ? _toMap(response['data']) : {};
  }
}
