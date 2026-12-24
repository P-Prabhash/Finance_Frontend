import '../models/dashboard_model.dart';
import '../models/budget_model.dart';
import '../models/prediction_model.dart';
import '../services/dashboard_service.dart';
import '../services/budget_service.dart';
import '../services/prediction_service.dart';

class FinanceRepository {
  final DashboardService _dashboardService = DashboardService();
  final BudgetService _budgetService = BudgetService();
  final PredictionService _predictionService = PredictionService();

  Future<DashboardModel> getDashboardSummary({int? month, int? year}) =>
      _dashboardService.getSummary(month: month, year: year);

  Future<BudgetModel?> getBudgetUtilization({int? month, int? year}) =>
      _budgetService.getBudgetUtilization(month: month, year: year);

  Future<PredictionModel> getForecast() =>
      _predictionService.getNextMonthForecast();
}
