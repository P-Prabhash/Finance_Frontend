import '../models/transaction_model.dart';
import '../services/transaction_service.dart';

class TransactionRepository {
  final TransactionService _transactionService = TransactionService();

  Future<Map<String, dynamic>> getTransactions({
    String? startDate,
    String? endDate,
    int? categoryId,
    String? paymentMode,
    String? transactionType,
    String? search,
    int page = 1,
    int perPage = 20,
  }) =>
      _transactionService.getTransactions(
        startDate: startDate,
        endDate: endDate,
        categoryId: categoryId,
        paymentMode: paymentMode,
        transactionType: transactionType,
        search: search,
        page: page,
        perPage: perPage,
      );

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
  }) =>
      _transactionService.createTransaction(
        transactionType: transactionType,
        amount: amount,
        categoryId: categoryId,
        merchantName: merchantName,
        description: description,
        transactionDate: transactionDate,
        paymentMode: paymentMode,
        entrySource: entrySource,
        documentId: documentId,
      );

  Future<TransactionModel> updateTransaction(int id, Map<String, dynamic> data) =>
      _transactionService.updateTransaction(id, data);

  Future<void> deleteTransaction(int id) =>
      _transactionService.deleteTransaction(id);
}
