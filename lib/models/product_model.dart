class ProductModel {
  final int id;
  final int? userId;
  final String barcode;
  final String productName;
  final String? brand;
  final int? categoryId;
  final String? categoryName;
  final double? referencePrice;
  final String? createdAt;

  ProductModel({
    required this.id,
    this.userId,
    required this.barcode,
    required this.productName,
    this.brand,
    this.categoryId,
    this.categoryName,
    this.referencePrice,
    this.createdAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] is int ? json['id'] : int.parse((json['id'] ?? 0).toString()),
      userId: json['user_id'] != null ? (json['user_id'] is int ? json['user_id'] : int.parse(json['user_id'].toString())) : null,
      barcode: json['barcode'] ?? '',
      productName: json['product_name'] ?? json['name'] ?? 'Unknown Product',
      brand: json['brand'],
      categoryId: json['category_id'] != null ? (json['category_id'] is int ? json['category_id'] : int.parse(json['category_id'].toString())) : null,
      categoryName: json['category_name'] ?? json['category'],
      referencePrice: json['reference_price'] != null ? (json['reference_price'] as num).toDouble() : (json['price'] != null ? (json['price'] as num).toDouble() : null),
      createdAt: json['created_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'barcode': barcode,
      'product_name': productName,
      'brand': brand,
      'category_id': categoryId,
      'reference_price': referencePrice,
    };
  }
}
