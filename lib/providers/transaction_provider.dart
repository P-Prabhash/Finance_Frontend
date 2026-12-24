import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/storage/secure_storage.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../services/transaction_service.dart';
import '../services/category_service.dart';
import 'dashboard_provider.dart';
import 'analytics_provider.dart';
import 'budget_provider.dart';
import 'prediction_provider.dart';

class TransactionState {
  final bool isLoading;
  final List<TransactionModel> transactions;
  final List<CategoryModel> categories;
  final int total;
  final int page;
  final int pages;
  final String? errorMessage;
  final String? searchQuery;
  final int? selectedCategoryId;
  final String? selectedPaymentMode;
  final String? selectedTransactionType;

  TransactionState({
    required this.isLoading,
    required this.transactions,
    required this.categories,
    required this.total,
    required this.page,
    required this.pages,
    this.errorMessage,
    this.searchQuery,
    this.selectedCategoryId,
    this.selectedPaymentMode,
    this.selectedTransactionType,
  });

  TransactionState copyWith({
    bool? isLoading,
    List<TransactionModel>? transactions,
    List<CategoryModel>? categories,
    int? total,
    int? page,
    int? pages,
    String? errorMessage,
    String? searchQuery,
    int? selectedCategoryId,
    String? selectedPaymentMode,
    String? selectedTransactionType,
  }) {
    return TransactionState(
      isLoading: isLoading ?? this.isLoading,
      transactions: transactions ?? this.transactions,
      categories: categories ?? this.categories,
      total: total ?? this.total,
      page: page ?? this.page,
      pages: pages ?? this.pages,
      errorMessage: errorMessage,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      selectedPaymentMode: selectedPaymentMode ?? this.selectedPaymentMode,
      selectedTransactionType: selectedTransactionType ?? this.selectedTransactionType,
    );
  }
}

class TransactionNotifier extends StateNotifier<TransactionState> {
  final Ref ref;
  final TransactionService _service = TransactionService();
  final CategoryService _categoryService = CategoryService();
  final SecureStorageService _storage = SecureStorageService();

  TransactionNotifier(this.ref)
      : super(TransactionState(
          isLoading: true,
          transactions: [],
          categories: [],
          total: 0,
          page: 1,
          pages: 1,
        )) {
    init();
  }

  Future<void> init() async {
    final token = await _storage.getAccessToken();
    if (token == null || token.isEmpty) {
      state = state.copyWith(isLoading: false);
      return;
    }
    await fetchCategories();
    await fetchTransactions();
  }

  void _invalidateRelatedProviders() {
    try {
      ref.read(dashboardProvider.notifier).refresh();
    } catch (_) {}
    try {
      ref.read(analyticsProvider.notifier).fetchAllAnalytics();
    } catch (_) {}
    try {
      ref.read(budgetProvider.notifier).fetchBudgets();
    } catch (_) {}
    try {
      ref.read(predictionProvider.notifier).fetchPredictions();
    } catch (_) {}
  }

  Future<void> fetchCategories() async {
    try {
      final cats = await _categoryService.getCategories();
      state = state.copyWith(categories: cats);
    } catch (_) {}
  }

  Future<void> fetchTransactions({int page = 1}) async {
    final token = await _storage.getAccessToken();
    if (token == null || token.isEmpty) {
      state = state.copyWith(isLoading: false);
      return;
    }

    final bool hasData = state.transactions.isNotEmpty;
    if (!hasData) {
      state = state.copyWith(isLoading: true, errorMessage: null, page: page);
    }

    try {
      final res = await _service.getTransactions(
        search: state.searchQuery,
        categoryId: state.selectedCategoryId,
        paymentMode: state.selectedPaymentMode,
        transactionType: state.selectedTransactionType,
        page: page,
      );
      state = state.copyWith(
        isLoading: false,
        transactions: res['transactions'] as List<TransactionModel>,
        total: res['total'] as int,
        page: res['page'] as int,
        pages: res['pages'] as int,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void setFilter({
    String? search,
    int? categoryId,
    String? paymentMode,
    String? transactionType,
  }) {
    state = state.copyWith(
      searchQuery: search,
      selectedCategoryId: categoryId,
      selectedPaymentMode: paymentMode,
      selectedTransactionType: transactionType,
    );
    fetchTransactions(page: 1);
  }

  Future<bool> createTransaction({
    required String transactionType,
    required double amount,
    int? categoryId,
    String? merchantName,
    String? description,
    String? transactionDate,
    String paymentMode = 'CASH',
  }) async {
    try {
      await _service.createTransaction(
        transactionType: transactionType,
        amount: amount,
        categoryId: categoryId,
        merchantName: merchantName,
        description: description,
        transactionDate: transactionDate,
        paymentMode: paymentMode,
      );
      await fetchTransactions(page: 1);
      _invalidateRelatedProviders();
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> updateTransaction(int id, Map<String, dynamic> data) async {
    try {
      await _service.updateTransaction(id, data);
      await fetchTransactions(page: state.page);
      _invalidateRelatedProviders();
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> deleteTransaction(int id) async {
    try {
      await _service.deleteTransaction(id);
      await fetchTransactions(page: state.page);
      _invalidateRelatedProviders();
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }
}

final transactionProvider = StateNotifierProvider<TransactionNotifier, TransactionState>((ref) {
  return TransactionNotifier(ref);
});
