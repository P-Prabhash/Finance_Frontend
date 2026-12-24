import '../config/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../models/prediction_model.dart';

class PredictionService {
  final ApiClient _apiClient = ApiClient();

  Map<String, dynamic> _toMap(dynamic item) {
    if (item is Map<String, dynamic>) return item;
    if (item is Map) return item.cast<String, dynamic>();
    throw FormatException('Expected Map structure, got ${item.runtimeType}');
  }

  Future<PredictionModel> getNextMonthForecast() async {
    final response = await _apiClient.get(ApiEndpoints.predictionsNextMonth);
    final rawData = response is Map ? (response['data'] ?? response) : response;
    return PredictionModel.fromJson(rawData is Map ? _toMap(rawData) : {});
  }

  Future<List<CategoryForecast>> getCategoryWiseForecast() async {
    final response = await _apiClient.get(ApiEndpoints.predictionsCategoryWise);
    final rawData = response is Map ? response['data'] : null;
    if (rawData is List) {
      return rawData
          .where((item) => item != null)
          .map((item) => CategoryForecast.fromJson(_toMap(item)))
          .toList();
    }
    return [];
  }

  Future<List<PredictionModel>> getHistory() async {
    final response = await _apiClient.get(ApiEndpoints.predictionsHistory);
    final rawData = response is Map ? response['data'] : null;
    if (rawData is List) {
      return rawData
          .where((item) => item != null)
          .map((item) => PredictionModel.fromJson(_toMap(item)))
          .toList();
    }
    return [];
  }

  Future<PredictionModel> generatePrediction() async {
    final response = await _apiClient.post(ApiEndpoints.predictionsGenerate);
    final rawData = response is Map ? (response['data'] ?? response) : response;
    return PredictionModel.fromJson(rawData is Map ? _toMap(rawData) : {});
  }
}
