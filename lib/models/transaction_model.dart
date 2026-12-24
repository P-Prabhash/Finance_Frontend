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

class TransactionModel {
  final int id;
  final int userId;
  final int? categoryId;
  final double amount;
  final String transactionType; // 'EXPENSE' or 'INCOME'
  final String merchantName;
  final String description;
  final String transactionDate;
  final String paymentMode; // 'CASH', 'UPI', 'CARD', 'NET_BANKING', 'OTHER'
  final String entrySource; // 'MANUAL', 'BARCODE', 'BANK_STATEMENT', 'RECEIPT_IMAGE'
  final bool isFlagged;
  final int? documentId;
  final String? categoryName;
  final String? categoryIcon;
  final List<dynamic>? items;
  final String? createdAt;

  TransactionModel({
    required this.id,
    required this.userId,
    this.categoryId,
    required this.amount,
    required this.transactionType,
    required this.merchantName,
    required this.description,
    required this.transactionDate,
    required this.paymentMode,
    required this.entrySource,
    this.isFlagged = false,
    this.documentId,
    this.categoryName,
    this.categoryIcon,
    this.items,
    this.createdAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: _parseInt(json['id'], 0, 'id'),
      userId: _parseInt(json['user_id'] ?? json['userId'], 0, 'user_id'),
      categoryId: (json['category_id'] ?? json['categoryId']) != null
          ? _parseInt(json['category_id'] ?? json['categoryId'], 0, 'category_id')
          : null,
      amount: _parseDouble(json['amount'], 'amount'),
      transactionType: (json['transaction_type'] ?? json['transactionType'] ?? 'EXPENSE').toString().toUpperCase(),
      merchantName: (json['merchant_name'] ?? json['merchantName'] ?? json['merchant'] ?? 'Merchant').toString(),
      description: (json['description'] ?? '').toString(),
      transactionDate: (json['transaction_date'] ?? json['transactionDate'] ?? json['date'] ?? DateTime.now().toIso8601String()).toString(),
      paymentMode: (json['payment_mode'] ?? json['paymentMode'] ?? 'CASH').toString(),
      entrySource: (json['entry_source'] ?? json['entrySource'] ?? 'MANUAL').toString(),
      isFlagged: json['is_flagged'] == true || json['isFlagged'] == true,
      documentId: (json['document_id'] ?? json['documentId']) != null
          ? _parseInt(json['document_id'] ?? json['documentId'], 0, 'document_id')
          : null,
      categoryName: (json['category_name'] ?? json['categoryName'] ?? json['category'] ?? 'Uncategorized').toString(),
      categoryIcon: (json['category_icon'] ?? json['categoryIcon'])?.toString(),
      items: json['items'] as List<dynamic>?,
      createdAt: (json['created_at'] ?? json['createdAt'])?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'category_id': categoryId,
      'amount': amount,
      'transaction_type': transactionType,
      'merchant_name': merchantName,
      'description': description,
      'transaction_date': transactionDate,
      'payment_mode': paymentMode,
      'entry_source': entrySource,
      'is_flagged': isFlagged,
      'document_id': documentId,
      'category_name': categoryName,
      'items': items,
    };
  }
}
