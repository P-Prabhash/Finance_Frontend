import '../config/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../models/analytics_model.dart';
import '../models/dashboard_model.dart';

class AnalyticsService {
  final ApiClient _apiClient = ApiClient();

  Map<String, dynamic> _toMap(dynamic item) {
    if (item is Map<String, dynamic>) return item;
    if (item is Map) return item.cast<String, dynamic>();
    throw FormatException('Expected Map structure, got ${item.runtimeType}');
  }

  Future<Map<String, dynamic>> getSummary() async {
    final response = await _apiClient.get(ApiEndpoints.analyticsSummary);
    final rawData = response is Map ? response['data'] : null;
    return rawData is Map ? _toMap(rawData) : {};
  }

  Future<List<MonthlyIncomeExpense>> getIncomeVsExpense({int months = 6}) async {
    final response = await _apiClient.get(
      ApiEndpoints.analyticsIncomeExpense,
      queryParameters: {'months': months},
    );
    final rawData = response is Map ? response['data'] : null;
    if (rawData is List) {
      return rawData
          .where((item) => item != null)
          .map((item) => MonthlyIncomeExpense.fromJson(_toMap(item)))
          .toList();
    }
    return [];
  }

  Future<List<CategorySpending>> getCategoryWise({int? month, int? year}) async {
    final queryParams = <String, dynamic>{};
    if (month != null) queryParams['month'] = month;
    if (year != null) queryParams['year'] = year;

    final response = await _apiClient.get(
      ApiEndpoints.analyticsCategoryWise,
      queryParameters: queryParams,
    );
    final rawData = response is Map ? response['data'] : null;
    if (rawData is List) {
      return rawData
          .where((item) => item != null)
          .map((item) => CategorySpending.fromJson(_toMap(item)))
          .toList();
    }
    return [];
  }

  Future<List<DailySpendingTrend>> getSpendingTrends({int days = 30}) async {
    final response = await _apiClient.get(
      ApiEndpoints.analyticsSpendingTrends,
      queryParameters: {'days': days},
    );
    final rawData = response is Map ? response['data'] : null;
    if (rawData is List) {
      return rawData
          .where((item) => item != null)
          .map((item) => DailySpendingTrend.fromJson(_toMap(item)))
          .toList();
    }
    return [];
  }

  Future<List<MonthlyIncomeExpense>> getSavings() async {
    final response = await _apiClient.get(ApiEndpoints.analyticsSavings);
    final rawData = response is Map ? response['data'] : null;
    if (rawData is List) {
      return rawData.where((item) => item != null).map((item) {
        final map = _toMap(item);
        final double sav = map['savings'] is num
            ? (map['savings'] as num).toDouble()
            : (double.tryParse((map['savings'] ?? 0).toString()) ?? 0.0);
        return MonthlyIncomeExpense(
          monthLabel: map['month_label']?.toString() ?? map['month']?.toString() ?? '',
          income: sav,
          expense: 0.0,
        );
      }).toList();
    }
    return [];
  }

  Future<List<RecurringExpense>> getRecurringExpenses() async {
    final response = await _apiClient.get(ApiEndpoints.analyticsRecurringExpenses);
    final rawData = response is Map ? response['data'] : null;
    if (rawData is List) {
      return rawData
          .where((item) => item != null)
          .map((item) => RecurringExpense.fromJson(_toMap(item)))
          .toList();
    }
    return [];
  }
}
