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

class MonthlyIncomeExpense {
  final String monthLabel;
  final double income;
  final double expense;

  MonthlyIncomeExpense({
    required this.monthLabel,
    required this.income,
    required this.expense,
  });

  factory MonthlyIncomeExpense.fromJson(Map<String, dynamic> json) {
    return MonthlyIncomeExpense(
      monthLabel: (json['month_label'] ?? json['month'] ?? '').toString(),
      income: _parseDouble(json['income'], 'income'),
      expense: _parseDouble(json['expense'], 'expense'),
    );
  }
}

class DailySpendingTrend {
  final String date;
  final double amount;

  DailySpendingTrend({
    required this.date,
    required this.amount,
  });

  factory DailySpendingTrend.fromJson(Map<String, dynamic> json) {
    return DailySpendingTrend(
      date: (json['date'] ?? '').toString(),
      amount: _parseDouble(json['amount'], 'amount'),
    );
  }
}

class RecurringExpense {
  final String merchantName;
  final double averageAmount;
  final String frequency;
  final int count;

  RecurringExpense({
    required this.merchantName,
    required this.averageAmount,
    required this.frequency,
    required this.count,
  });

  factory RecurringExpense.fromJson(Map<String, dynamic> json) {
    return RecurringExpense(
      merchantName: (json['merchant_name'] ?? json['merchant'] ?? 'Subscription').toString(),
      averageAmount: _parseDouble(json['average_amount'] ?? json['estimated_amount'] ?? json['amount'], 'averageAmount'),
      frequency: (json['frequency'] ?? json['estimated_frequency'] ?? 'Monthly').toString(),
      count: _parseInt(json['count'] ?? json['occurrences'], 1, 'count'),
    );
  }
}
