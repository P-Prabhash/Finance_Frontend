import '../config/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../models/budget_model.dart';

class BudgetService {
  final ApiClient _apiClient = ApiClient();

  Future<List<BudgetModel>> getBudgets() async {
    final response = await _apiClient.get(ApiEndpoints.budgets);
    if (response['data'] != null && response['data'] is List) {
      return (response['data'] as List)
          .map((item) => BudgetModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<BudgetModel> createBudget({
    required int categoryId,
    required int month,
    required int year,
    required double budgetAmount,
    double alertThreshold = 80.0,
  }) async {
    final response = await _apiClient.post(
      ApiEndpoints.budgets,
      data: {
        'category_id': categoryId,
        'month': month,
        'year': year,
        'budget_amount': budgetAmount,
        'alert_threshold': alertThreshold,
      },
    );
    return BudgetModel.fromJson(response['data']);
  }

  Future<BudgetModel> updateBudget(int id, Map<String, dynamic> data) async {
    final response = await _apiClient.put('${ApiEndpoints.budgets}/$id', data: data);
    return BudgetModel.fromJson(response['data']);
  }

  Future<void> deleteBudget(int id) async {
    await _apiClient.delete('${ApiEndpoints.budgets}/$id');
  }

  Future<BudgetModel?> getBudgetUtilization({int? month, int? year}) async {
    final queryParams = <String, dynamic>{};
    if (month != null) queryParams['month'] = month;
    if (year != null) queryParams['year'] = year;

    final response = await _apiClient.get(
      ApiEndpoints.budgetUtilization,
      queryParameters: queryParams,
    );

    if (response['data'] != null && response['data'] is List) {
      final list = response['data'] as List;
      if (list.isEmpty) return null;

      double totalBudget = 0.0;
      double totalSpent = 0.0;
      final categoryBudgets = <CategoryBudget>[];

      for (final item in list) {
        if (item is Map<String, dynamic>) {
          final catB = CategoryBudget.fromJson(item);
          categoryBudgets.add(catB);
          totalBudget += catB.limit;
          totalSpent += catB.spent;
        }
      }

      final first = list.first as Map<String, dynamic>;
      return BudgetModel(
        id: first['budget_id'] is int ? first['budget_id'] : (int.tryParse(first['budget_id'].toString()) ?? 1),
        userId: 1,
        month: month ?? DateTime.now().month,
        year: year ?? DateTime.now().year,
        monthlyBudget: totalBudget,
        spentAmount: totalSpent,
        categoryBudgets: categoryBudgets,
      );
    } else if (response['data'] != null && response['data'] is Map<String, dynamic>) {
      return BudgetModel.fromJson(response['data'] as Map<String, dynamic>);
    }
    return null;
  }

  Future<List<String>> getRecommendations() async {
    final response = await _apiClient.get(ApiEndpoints.budgetRecommendations);
    if (response['data'] != null && response['data'] is List) {
      return (response['data'] as List).map((e) => e.toString()).toList();
    }
    return [];
  }
}
