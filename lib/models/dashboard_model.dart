import 'transaction_model.dart';

double _parseDouble(dynamic val, [String fieldName = '']) {
  if (val == null) return 0.0;
  if (val is num) return val.toDouble();
  if (val is String) {
    final parsed = double.tryParse(val);
    if (parsed != null) return parsed;
  }
  throw FormatException('Invalid numeric value for field "$fieldName": $val');
}

int? _parseInt(dynamic val, [String fieldName = '']) {
  if (val == null) return null;
  if (val is int) return val;
  if (val is num) return val.toInt();
  if (val is String) {
    final parsed = int.tryParse(val);
    if (parsed != null) return parsed;
  }
  throw FormatException('Invalid integer value for field "$fieldName": $val');
}

Map<String, dynamic> _toMap(dynamic item) {
  if (item is Map<String, dynamic>) return item;
  if (item is Map) return item.cast<String, dynamic>();
  throw FormatException('Expected JSON object map, got ${item.runtimeType}');
}

class CategorySpending {
  final String categoryName;
  final double amount;
  final double percentage;
  final String? color;

  CategorySpending({
    required this.categoryName,
    required this.amount,
    required this.percentage,
    this.color,
  });

  factory CategorySpending.fromJson(Map<String, dynamic> json) {
    return CategorySpending(
      categoryName: (json['category_name'] ?? json['category'] ?? json['name'] ?? 'Others').toString(),
      amount: _parseDouble(json['amount'] ?? json['total_amount'] ?? json['total'] ?? json['spending'], 'amount'),
      percentage: _parseDouble(json['percentage'] ?? json['percent'], 'percentage'),
      color: json['color']?.toString() ?? json['category_color']?.toString(),
    );
  }
}

class DashboardModel {
  final int? month;
  final int? year;
  final double totalIncome;
  final double totalExpenses;
  final double netSavings;
  final double monthlyBudget;
  final double remainingBudget;
  final double budgetUtilization;
  final List<CategorySpending> categoryWise;
  final List<TransactionModel> recentTransactions;

  DashboardModel({
    this.month,
    this.year,
    required this.totalIncome,
    required this.totalExpenses,
    required this.netSavings,
    required this.monthlyBudget,
    required this.remainingBudget,
    required this.budgetUtilization,
    required this.categoryWise,
    required this.recentTransactions,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    List<CategorySpending> catList = [];
    final rawCat = json['category_breakdown'] ?? json['category_wise'] ?? json['categories'];
    if (rawCat is List) {
      catList = rawCat
          .where((item) => item != null)
          .map((item) => CategorySpending.fromJson(_toMap(item)))
          .toList();
    }

    List<TransactionModel> recentList = [];
    final rawRecent = json['recent_transactions'] ?? json['transactions'];
    if (rawRecent is List) {
      recentList = rawRecent
          .where((item) => item != null)
          .map((item) => TransactionModel.fromJson(_toMap(item)))
          .toList();
    }

    final double inc = _parseDouble(json['total_income'], 'total_income');
    final double exp = _parseDouble(json['total_expenses'] ?? json['total_expense'], 'total_expenses');
    final double savings = _parseDouble(json['net_savings'], 'net_savings');
    final double budget = _parseDouble(json['monthly_budget'], 'monthly_budget');
    final double remaining = _parseDouble(json['remaining_budget'], 'remaining_budget');
    final double utilization = _parseDouble(json['budget_utilization_percentage'] ?? json['budget_utilization'], 'budget_utilization');
    final int? m = _parseInt(json['month'], 'month');
    final int? y = _parseInt(json['year'], 'year');

    return DashboardModel(
      month: m,
      year: y,
      totalIncome: inc,
      totalExpenses: exp,
      netSavings: savings,
      monthlyBudget: budget,
      remainingBudget: remaining,
      budgetUtilization: utilization,
      categoryWise: catList,
      recentTransactions: recentList,
    );
  }

  factory DashboardModel.empty() {
    return DashboardModel(
      totalIncome: 0.0,
      totalExpenses: 0.0,
      netSavings: 0.0,
      monthlyBudget: 0.0,
      remainingBudget: 0.0,
      budgetUtilization: 0.0,
      categoryWise: [],
      recentTransactions: [],
    );
  }
}
