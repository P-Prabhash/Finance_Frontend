double _parseDouble(dynamic val, [String fieldName = '']) {
  if (val == null) return 0.0;
  if (val is num) return val.toDouble();
  if (val is String) {
    final parsed = double.tryParse(val);
    if (parsed != null) return parsed;
  }
  throw FormatException('Invalid numeric value for field "$fieldName": $val');
}

Map<String, dynamic> _toMap(dynamic item) {
  if (item is Map<String, dynamic>) return item;
  if (item is Map) return item.cast<String, dynamic>();
  throw FormatException('Expected Map item, got ${item.runtimeType}');
}

class CategoryForecast {
  final String categoryName;
  final double predictedAmount;

  CategoryForecast({
    required this.categoryName,
    required this.predictedAmount,
  });

  factory CategoryForecast.fromJson(Map<String, dynamic> json) {
    return CategoryForecast(
      categoryName: (json['category_name'] ?? json['category'] ?? 'General').toString(),
      predictedAmount: _parseDouble(json['predicted_amount'] ?? json['amount'], 'predictedAmount'),
    );
  }
}

class HistoryPoint {
  final String monthLabel;
  final double actualAmount;
  final double? predictedAmount;

  HistoryPoint({
    required this.monthLabel,
    required this.actualAmount,
    this.predictedAmount,
  });

  factory HistoryPoint.fromJson(Map<String, dynamic> json) {
    return HistoryPoint(
      monthLabel: (json['month_label'] ?? json['month'] ?? '').toString(),
      actualAmount: _parseDouble(json['actual_amount'] ?? json['actual'] ?? json['amount'], 'actualAmount'),
      predictedAmount: json['predicted_amount'] != null ? _parseDouble(json['predicted_amount'], 'predictedAmount') : null,
    );
  }
}

class PredictionModel {
  final String targetMonth;
  final double predictedTotalExpense;
  final List<CategoryForecast> categoryForecasts;
  final List<HistoryPoint> history;
  final String generationDate;
  final bool hasSufficientData;

  PredictionModel({
    required this.targetMonth,
    required this.predictedTotalExpense,
    required this.categoryForecasts,
    required this.history,
    required this.generationDate,
    this.hasSufficientData = true,
  });

  factory PredictionModel.fromJson(Map<String, dynamic> json) {
    List<CategoryForecast> catList = [];
    final rawCat = json['category_forecasts'] ?? json['categories'];
    if (rawCat is List) {
      catList = rawCat
          .where((item) => item != null)
          .map((item) => CategoryForecast.fromJson(_toMap(item)))
          .toList();
    }

    List<HistoryPoint> histList = [];
    final rawHist = json['history'] ?? json['historical_comparison'];
    if (rawHist is List) {
      histList = rawHist
          .where((item) => item != null)
          .map((item) => HistoryPoint.fromJson(_toMap(item)))
          .toList();
    }

    final bool sufficient = json['data_sufficiency'] == true || json['has_sufficient_data'] == true;

    String monthLabel = 'Next Month';
    if (json['prediction_month'] != null && json['prediction_year'] != null) {
      monthLabel = '${json['prediction_month']}/${json['prediction_year']}';
    } else if (json['target_month'] != null) {
      monthLabel = json['target_month'].toString();
    }

    return PredictionModel(
      targetMonth: monthLabel,
      predictedTotalExpense: _parseDouble(json['predicted_total_expense'] ?? json['predicted_amount'], 'predictedTotalExpense'),
      categoryForecasts: catList,
      history: histList,
      generationDate: (json['created_at'] ?? json['generation_date'] ?? DateTime.now().toIso8601String()).toString(),
      hasSufficientData: sufficient,
    );
  }
}
