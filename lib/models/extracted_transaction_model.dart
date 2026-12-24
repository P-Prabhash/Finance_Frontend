class ExtractedTransactionModel {
  final int id;
  final int documentId;
  final String transactionDate;
  final double amount;
  final String merchantName;
  final String description;
  final String transactionType; // 'EXPENSE' or 'INCOME'
  final int? predictedCategoryId;
  final String? predictedCategoryName;
  final String paymentMode;
  final double confidenceScore;
  final bool isDuplicate;
  bool isSelected;

  ExtractedTransactionModel({
    required this.id,
    required this.documentId,
    required this.transactionDate,
    required this.amount,
    required this.merchantName,
    required this.description,
    required this.transactionType,
    this.predictedCategoryId,
    this.predictedCategoryName,
    this.paymentMode = 'CASH',
    this.confidenceScore = 0.95,
    this.isDuplicate = false,
    this.isSelected = true,
  });

  factory ExtractedTransactionModel.fromJson(Map<String, dynamic> json) {
    return ExtractedTransactionModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      documentId: json['document_id'] is int ? json['document_id'] : int.parse((json['document_id'] ?? 0).toString()),
      transactionDate: json['transaction_date'] ?? json['date'] ?? DateTime.now().toIso8601String(),
      amount: (json['amount'] is num) ? (json['amount'] as num).toDouble() : double.parse((json['amount'] ?? 0).toString()),
      merchantName: json['merchant_name'] ?? json['merchant'] ?? 'Extracted Merchant',
      description: json['description'] ?? '',
      transactionType: (json['transaction_type'] ?? 'EXPENSE').toString().toUpperCase(),
      predictedCategoryId: json['predicted_category_id'] != null ? (json['predicted_category_id'] is int ? json['predicted_category_id'] : int.parse(json['predicted_category_id'].toString())) : null,
      predictedCategoryName: json['predicted_category_name'] ?? json['category_name'] ?? json['category'] ?? 'General',
      paymentMode: json['payment_mode'] ?? 'CASH',
      confidenceScore: json['confidence_score'] != null ? (json['confidence_score'] as num).toDouble() : 0.95,
      isDuplicate: json['is_duplicate'] ?? false,
      isSelected: true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'document_id': documentId,
      'transaction_date': transactionDate,
      'amount': amount,
      'merchant_name': merchantName,
      'description': description,
      'transaction_type': transactionType,
      'predicted_category_id': predictedCategoryId,
      'predicted_category_name': predictedCategoryName,
      'payment_mode': paymentMode,
      'confidence_score': confidenceScore,
      'is_duplicate': isDuplicate,
    };
  }
}
