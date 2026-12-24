double _parseDouble(dynamic val, [String fieldName = '']) {
  if (val == null) return 0.0;
  if (val is num) return val.toDouble();
  if (val is String) {
    final parsed = double.tryParse(val);
    if (parsed != null) return parsed;
  }
  throw FormatException('Invalid numeric value for field "$fieldName": $val');
}

int _parseInt(dynamic val, [int defaultValue = 0, String fieldName = '']) {
  if (val == null) return defaultValue;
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
  throw FormatException('Expected Map item, got ${item.runtimeType}');
}

class CategoryBudget {
  final int categoryId;
  final String categoryName;
  final double limit;
  final double spent;

  CategoryBudget({
    required this.categoryId,
    required this.categoryName,
    required this.limit,
    required this.spent,
  });

  factory CategoryBudget.fromJson(Map<String, dynamic> json) {
    return CategoryBudget(
      categoryId: _parseInt(json['category_id'] ?? json['id'], 0, 'category_id'),
      categoryName: (json['category_name'] ?? json['category'] ?? 'General').toString(),
      limit: _parseDouble(json['limit'] ?? json['budget'] ?? json['budget_amount'], 'limit'),
      spent: _parseDouble(json['spent'] ?? json['spent_amount'], 'spent'),
    );
  }
}

class BudgetModel {
  final int id;
  final int userId;
  final int month;
  final int year;
  final double monthlyBudget;
  final double spentAmount;
  final double warningThreshold;
  final List<CategoryBudget> categoryBudgets;
  final List<String> recommendations;

  BudgetModel({
    required this.id,
    required this.userId,
    required this.month,
    required this.year,
    required this.monthlyBudget,
    this.spentAmount = 0.0,
    this.warningThreshold = 0.8,
    this.categoryBudgets = const [],
    this.recommendations = const [],
  });

  double get utilizationPercentage => monthlyBudget > 0 ? (spentAmount / monthlyBudget) * 100 : 0.0;
  double get remainingBudget => monthlyBudget - spentAmount;

  factory BudgetModel.fromJson(Map<String, dynamic> json) {
    List<CategoryBudget> catBudgets = [];
    final rawCatList = json['category_budgets'] ?? json['categories'] ?? json['budgets'];
    if (rawCatList is List) {
      catBudgets = rawCatList
          .where((item) => item != null)
          .map((item) => CategoryBudget.fromJson(_toMap(item)))
          .toList();
    }

    final recs = (json['recommendations'] as List? ?? []).map((e) => e.toString()).toList();

    return BudgetModel(
      id: _parseInt(json['id'], 0, 'id'),
      userId: _parseInt(json['user_id'], 0, 'user_id'),
      month: _parseInt(json['month'], DateTime.now().month, 'month'),
      year: _parseInt(json['year'], DateTime.now().year, 'year'),
      monthlyBudget: _parseDouble(json['monthly_budget'] ?? json['total_budget'] ?? json['budget_amount'], 'monthly_budget'),
      spentAmount: _parseDouble(json['total_spent'] ?? json['spent_amount'] ?? json['spent'], 'spentAmount'),
      warningThreshold: _parseDouble(json['warning_threshold'] ?? json['alert_threshold'], 'warning_threshold'),
      categoryBudgets: catBudgets,
      recommendations: recs,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'month': month,
      'year': year,
      'monthly_budget': monthlyBudget,
      'warning_threshold': warningThreshold,
    };
  }
}
