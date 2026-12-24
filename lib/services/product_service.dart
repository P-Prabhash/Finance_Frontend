import '../config/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../models/product_model.dart';

class ProductService {
  final ApiClient _apiClient = ApiClient();

  Future<ProductModel?> lookupBarcode(String code) async {
    try {
      final response = await _apiClient.get('${ApiEndpoints.barcodeLookup}/$code');
      if (response['data'] != null) {
        return ProductModel.fromJson(response['data']);
      }
    } catch (_) {}
    return null;
  }

  Future<ProductModel> registerProduct({
    required String barcode,
    required String productName,
    String? brand,
    int? categoryId,
    double? referencePrice,
  }) async {
    final response = await _apiClient.post(
      ApiEndpoints.products,
      data: {
        'barcode': barcode,
        'product_name': productName,
        if (brand != null) 'brand': brand,
        if (categoryId != null) 'category_id': categoryId,
        if (referencePrice != null) 'reference_price': referencePrice,
      },
    );
    return ProductModel.fromJson(response['data']);
  }

  Future<List<ProductModel>> getUserProducts() async {
    final response = await _apiClient.get(ApiEndpoints.products);
    if (response['data'] != null && response['data'] is List) {
      return (response['data'] as List)
          .map((item) => ProductModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<ProductModel> updateProduct(int id, Map<String, dynamic> data) async {
    final response = await _apiClient.put('${ApiEndpoints.products}/$id', data: data);
    return ProductModel.fromJson(response['data']);
  }
}
