import '../config/api_endpoints.dart';
import '../core/network/api_client.dart';

class BarcodeService {
  final ApiClient _apiClient = ApiClient();

  Future<Map<String, dynamic>> validateBarcode(String barcode) async {
    final response = await _apiClient.post(
      ApiEndpoints.barcodeValidate,
      data: {'barcode': barcode},
    );
    return response['data'] ?? {};
  }

  Future<Map<String, dynamic>> addBarcodeExpense({
    required String barcode,
    required double purchasePrice,
    int quantity = 1,
    String? merchantName,
    String paymentMode = 'CASH',
    String? transactionDate,
  }) async {
    final response = await _apiClient.post(
      ApiEndpoints.barcodeAddExpense,
      data: {
        'barcode': barcode,
        'purchase_price': purchasePrice,
        'quantity': quantity,
        if (merchantName != null) 'merchant_name': merchantName,
        'payment_mode': paymentMode,
        if (transactionDate != null) 'transaction_date': transactionDate,
      },
    );
    return response['data'] ?? {};
  }
}
