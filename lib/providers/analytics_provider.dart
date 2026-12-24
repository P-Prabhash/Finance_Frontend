import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/storage/secure_storage.dart';
import '../models/analytics_model.dart';
import '../models/dashboard_model.dart';
import '../services/analytics_service.dart';

class AnalyticsState {
  final bool isLoading;
  final List<MonthlyIncomeExpense> incomeVsExpense;
  final List<CategorySpending> categoryWise;
  final List<DailySpendingTrend> spendingTrends;
  final List<MonthlyIncomeExpense> savingsTrend;
  final List<RecurringExpense> recurringExpenses;
  final String? errorMessage;
  final int selectedTab;

  AnalyticsState({
    required this.isLoading,
    required this.incomeVsExpense,
    required this.categoryWise,
    required this.spendingTrends,
    required this.savingsTrend,
    required this.recurringExpenses,
    this.errorMessage,
    this.selectedTab = 0,
  });

  AnalyticsState copyWith({
    bool? isLoading,
    List<MonthlyIncomeExpense>? incomeVsExpense,
    List<CategorySpending>? categoryWise,
    List<DailySpendingTrend>? spendingTrends,
    List<MonthlyIncomeExpense>? savingsTrend,
    List<RecurringExpense>? recurringExpenses,
    String? errorMessage,
    int? selectedTab,
  }) {
    return AnalyticsState(
      isLoading: isLoading ?? this.isLoading,
      incomeVsExpense: incomeVsExpense ?? this.incomeVsExpense,
      categoryWise: categoryWise ?? this.categoryWise,
      spendingTrends: spendingTrends ?? this.spendingTrends,
      savingsTrend: savingsTrend ?? this.savingsTrend,
      recurringExpenses: recurringExpenses ?? this.recurringExpenses,
      errorMessage: errorMessage,
      selectedTab: selectedTab ?? this.selectedTab,
    );
  }
}

class AnalyticsNotifier extends StateNotifier<AnalyticsState> {
  final AnalyticsService _service = AnalyticsService();
  final SecureStorageService _storage = SecureStorageService();

  AnalyticsNotifier()
      : super(AnalyticsState(
          isLoading: true,
          incomeVsExpense: [],
          categoryWise: [],
          spendingTrends: [],
          savingsTrend: [],
          recurringExpenses: [],
        )) {
    fetchAllAnalytics();
  }

  Future<void> fetchAllAnalytics() async {
    final token = await _storage.getAccessToken();
    if (token == null || token.isEmpty) {
      state = state.copyWith(isLoading: false);
      return;
    }

    final bool hasData = state.incomeVsExpense.isNotEmpty || state.categoryWise.isNotEmpty;
    if (!hasData) {
      state = state.copyWith(isLoading: true, errorMessage: null);
    }

    try {
      final incExp = await _service.getIncomeVsExpense();
      final catWise = await _service.getCategoryWise();
      final trends = await _service.getSpendingTrends();
      final savings = await _service.getSavings();
      final recurring = await _service.getRecurringExpenses();

      state = state.copyWith(
        isLoading: false,
        incomeVsExpense: incExp,
        categoryWise: catWise,
        spendingTrends: trends,
        savingsTrend: savings,
        recurringExpenses: recurring,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void setSelectedTab(int index) {
    state = state.copyWith(selectedTab: index);
  }
}

final analyticsProvider = StateNotifierProvider<AnalyticsNotifier, AnalyticsState>((ref) {
  return AnalyticsNotifier();
});
