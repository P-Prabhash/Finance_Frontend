import '../config/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../models/category_model.dart';

class CategoryService {
  final ApiClient _apiClient = ApiClient();

  Future<List<CategoryModel>> getCategories() async {
    final response = await _apiClient.get(ApiEndpoints.categories);
    if (response['data'] != null && response['data'] is List) {
      return (response['data'] as List)
          .map((item) => CategoryModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    return [];
  }
}
