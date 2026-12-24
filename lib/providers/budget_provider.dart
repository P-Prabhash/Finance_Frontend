import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/storage/secure_storage.dart';
import '../models/budget_model.dart';
import '../services/budget_service.dart';
import 'dashboard_provider.dart';
import 'analytics_provider.dart';

class BudgetState {
  final bool isLoading;
  final BudgetModel? currentBudget;
  final List<BudgetModel> allBudgets;
  final List<String> recommendations;
  final String? errorMessage;
  final int selectedMonth;
  final int selectedYear;

  BudgetState({
    required this.isLoading,
    this.currentBudget,
    required this.allBudgets,
    required this.recommendations,
    this.errorMessage,
    required this.selectedMonth,
    required this.selectedYear,
  });

  BudgetState copyWith({
    bool? isLoading,
    BudgetModel? currentBudget,
    List<BudgetModel>? allBudgets,
    List<String>? recommendations,
    String? errorMessage,
    int? selectedMonth,
    int? selectedYear,
  }) {
    return BudgetState(
      isLoading: isLoading ?? this.isLoading,
      currentBudget: currentBudget ?? this.currentBudget,
      allBudgets: allBudgets ?? this.allBudgets,
      recommendations: recommendations ?? this.recommendations,
      errorMessage: errorMessage,
      selectedMonth: selectedMonth ?? this.selectedMonth,
      selectedYear: selectedYear ?? this.selectedYear,
    );
  }
}

class BudgetNotifier extends StateNotifier<BudgetState> {
  final Ref ref;
  final BudgetService _service = BudgetService();
  final SecureStorageService _storage = SecureStorageService();

  BudgetNotifier(this.ref)
      : super(BudgetState(
          isLoading: true,
          allBudgets: [],
          recommendations: [],
          selectedMonth: DateTime.now().month,
          selectedYear: DateTime.now().year,
        )) {
    fetchBudgets();
  }

  void _invalidateRelatedProviders() {
    try {
      ref.read(dashboardProvider.notifier).refresh();
    } catch (_) {}
    try {
      ref.read(analyticsProvider.notifier).fetchAllAnalytics();
    } catch (_) {}
  }

  Future<void> fetchBudgets() async {
    final token = await _storage.getAccessToken();
    if (token == null || token.isEmpty) {
      state = state.copyWith(isLoading: false);
      return;
    }

    final bool hasData = state.allBudgets.isNotEmpty || state.currentBudget != null;
    if (!hasData) {
      state = state.copyWith(isLoading: true, errorMessage: null);
    }

    try {
      final budgets = await _service.getBudgets();
      final utilization = await _service.getBudgetUtilization(
        month: state.selectedMonth,
        year: state.selectedYear,
      );
      final recs = await _service.getRecommendations();

      state = state.copyWith(
        isLoading: false,
        allBudgets: budgets,
        currentBudget: utilization,
        recommendations: recs,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<bool> createBudget({
    required int categoryId,
    required double budgetAmount,
    double alertThreshold = 80.0,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await _service.createBudget(
        categoryId: categoryId,
        month: state.selectedMonth,
        year: state.selectedYear,
        budgetAmount: budgetAmount,
        alertThreshold: alertThreshold,
      );
      await fetchBudgets();
      _invalidateRelatedProviders();
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> updateBudget(int id, double budgetAmount, double alertThreshold) async {
    try {
      await _service.updateBudget(id, {
        'budget_amount': budgetAmount,
        'alert_threshold': alertThreshold,
      });
      await fetchBudgets();
      _invalidateRelatedProviders();
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> deleteBudget(int id) async {
    try {
      await _service.deleteBudget(id);
      await fetchBudgets();
      _invalidateRelatedProviders();
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }
}

final budgetProvider = StateNotifierProvider<BudgetNotifier, BudgetState>((ref) {
  return BudgetNotifier(ref);
});
