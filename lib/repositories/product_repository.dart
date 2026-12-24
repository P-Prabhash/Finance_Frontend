import '../models/product_model.dart';
import '../services/product_service.dart';

class ProductRepository {
  final ProductService _productService = ProductService();

  Future<ProductModel?> lookupBarcode(String code) =>
      _productService.lookupBarcode(code);

  Future<ProductModel> registerProduct({
    required String barcode,
    required String productName,
    String? brand,
    int? categoryId,
    double? referencePrice,
  }) =>
      _productService.registerProduct(
        barcode: barcode,
        productName: productName,
        brand: brand,
        categoryId: categoryId,
        referencePrice: referencePrice,
      );

  Future<List<ProductModel>> getUserProducts() =>
      _productService.getUserProducts();
}
