import '../config/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../models/transaction_model.dart';

class TransactionService {
  final ApiClient _apiClient = ApiClient();

  Future<Map<String, dynamic>> getTransactions({
    String? startDate,
    String? endDate,
    int? categoryId,
    String? paymentMode,
    String? transactionType,
    String? search,
    int page = 1,
    int perPage = 20,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'per_page': perPage,
    };

    if (startDate != null && startDate.isNotEmpty) queryParams['start_date'] = startDate;
    if (endDate != null && endDate.isNotEmpty) queryParams['end_date'] = endDate;
    if (categoryId != null) queryParams['category_id'] = categoryId;
    if (paymentMode != null && paymentMode.isNotEmpty) queryParams['payment_mode'] = paymentMode;
    if (transactionType != null && transactionType.isNotEmpty) queryParams['transaction_type'] = transactionType;
    if (search != null && search.isNotEmpty) queryParams['search'] = search;

    final response = await _apiClient.get(
      ApiEndpoints.transactions,
      queryParameters: queryParams,
    );

    final data = response['data'];
    if (data != null) {
      final txns = (data['transactions'] as List? ?? [])
          .map((item) => TransactionModel.fromJson(item as Map<String, dynamic>))
          .toList();
      return {
        'transactions': txns,
        'total': data['total'] ?? 0,
        'page': data['page'] ?? 1,
        'pages': data['pages'] ?? 1,
        'per_page': data['per_page'] ?? perPage,
      };
    }
    return {'transactions': <TransactionModel>[], 'total': 0, 'page': 1, 'pages': 1, 'per_page': perPage};
  }

  Future<TransactionModel> createTransaction({
    required String transactionType,
    required double amount,
    int? categoryId,
    String? merchantName,
    String? description,
    String? transactionDate,
    String paymentMode = 'CASH',
    String entrySource = 'MANUAL',
    int? documentId,
    List<dynamic>? items,
  }) async {
    final response = await _apiClient.post(
      ApiEndpoints.transactions,
      data: {
        'transaction_type': transactionType,
        'amount': amount,
        if (categoryId != null) 'category_id': categoryId,
        'merchant_name': merchantName ?? 'General',
        'description': description ?? '',
        if (transactionDate != null) 'transaction_date': transactionDate,
        'payment_mode': paymentMode,
        'entry_source': entrySource,
        if (documentId != null) 'document_id': documentId,
        if (items != null) 'items': items,
      },
    );
    return TransactionModel.fromJson(response['data']);
  }

  Future<TransactionModel> getTransactionById(int id) async {
    final response = await _apiClient.get('${ApiEndpoints.transactions}/$id');
    return TransactionModel.fromJson(response['data']);
  }

  Future<TransactionModel> updateTransaction(int id, Map<String, dynamic> data) async {
    final response = await _apiClient.put('${ApiEndpoints.transactions}/$id', data: data);
    return TransactionModel.fromJson(response['data']);
  }

  Future<void> deleteTransaction(int id) async {
    await _apiClient.delete('${ApiEndpoints.transactions}/$id');
  }

  Future<Map<String, dynamic>> classifyTransaction(String merchantName, String description) async {
    final response = await _apiClient.post(
      ApiEndpoints.classifyTransaction,
      data: {
        'merchant_name': merchantName,
        'description': description,
      },
    );
    return response['data'] ?? {};
  }
}
