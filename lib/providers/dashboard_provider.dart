import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/storage/secure_storage.dart';
import '../models/dashboard_model.dart';
import '../services/dashboard_service.dart';

class DashboardState {
  final bool isLoading;
  final DashboardModel dashboard;
  final String? errorMessage;
  final int? selectedMonth;
  final int? selectedYear;

  DashboardState({
    required this.isLoading,
    required this.dashboard,
    this.errorMessage,
    this.selectedMonth,
    this.selectedYear,
  });

  DashboardState copyWith({
    bool? isLoading,
    DashboardModel? dashboard,
    String? errorMessage,
    int? selectedMonth,
    int? selectedYear,
  }) {
    return DashboardState(
      isLoading: isLoading ?? this.isLoading,
      dashboard: dashboard ?? this.dashboard,
      errorMessage: errorMessage,
      selectedMonth: selectedMonth ?? this.selectedMonth,
      selectedYear: selectedYear ?? this.selectedYear,
    );
  }
}

class DashboardNotifier extends StateNotifier<DashboardState> {
  final DashboardService _service = DashboardService();
  final SecureStorageService _storage = SecureStorageService();

  DashboardNotifier()
      : super(DashboardState(
          isLoading: true,
          dashboard: DashboardModel.empty(),
        )) {
    fetchDashboard();
  }

  Future<void> fetchDashboard({int? month, int? year}) async {
    final token = await _storage.getAccessToken();
    if (token == null || token.isEmpty) {
      state = state.copyWith(isLoading: false);
      return;
    }

    final bool hasData = state.dashboard.totalIncome != 0 ||
        state.dashboard.totalExpenses != 0 ||
        state.dashboard.categoryWise.isNotEmpty ||
        state.dashboard.recentTransactions.isNotEmpty;

    if (!hasData) {
      state = state.copyWith(isLoading: true, errorMessage: null);
    }

    state = state.copyWith(
      selectedMonth: month ?? state.selectedMonth,
      selectedYear: year ?? state.selectedYear,
    );

    try {
      final summary = await _service.getSummary(
        month: state.selectedMonth,
        year: state.selectedYear,
      );
      state = state.copyWith(
        isLoading: false,
        dashboard: summary,
        selectedMonth: summary.month ?? state.selectedMonth,
        selectedYear: summary.year ?? state.selectedYear,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void refresh() {
    fetchDashboard(month: state.selectedMonth, year: state.selectedYear);
  }
}

final dashboardProvider = StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  return DashboardNotifier();
});
