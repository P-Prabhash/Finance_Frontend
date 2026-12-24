import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/storage/secure_storage.dart';
import '../models/prediction_model.dart';
import '../services/prediction_service.dart';

class PredictionState {
  final bool isLoading;
  final PredictionModel? forecast;
  final List<CategoryForecast> categoryForecasts;
  final String? errorMessage;

  PredictionState({
    required this.isLoading,
    this.forecast,
    required this.categoryForecasts,
    this.errorMessage,
  });

  PredictionState copyWith({
    bool? isLoading,
    PredictionModel? forecast,
    List<CategoryForecast>? categoryForecasts,
    String? errorMessage,
  }) {
    return PredictionState(
      isLoading: isLoading ?? this.isLoading,
      forecast: forecast ?? this.forecast,
      categoryForecasts: categoryForecasts ?? this.categoryForecasts,
      errorMessage: errorMessage,
    );
  }
}

class PredictionNotifier extends StateNotifier<PredictionState> {
  final PredictionService _service = PredictionService();
  final SecureStorageService _storage = SecureStorageService();

  PredictionNotifier()
      : super(PredictionState(
          isLoading: true,
          categoryForecasts: [],
        )) {
    fetchPrediction();
  }

  Future<void> fetchPrediction() async {
    final token = await _storage.getAccessToken();
    if (token == null || token.isEmpty) {
      state = state.copyWith(isLoading: false);
      return;
    }

    final bool hasData = state.forecast != null;
    if (!hasData) {
      state = state.copyWith(isLoading: true, errorMessage: null);
    }

    try {
      final model = await _service.getNextMonthForecast();
      final catForecasts = await _service.getCategoryWiseForecast();
      state = state.copyWith(
        isLoading: false,
        forecast: model,
        categoryForecasts: catForecasts,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> fetchPredictions() => fetchPrediction();

  Future<void> generateNewPrediction() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final model = await _service.generatePrediction();
      final catForecasts = await _service.getCategoryWiseForecast();
      state = state.copyWith(
        isLoading: false,
        forecast: model,
        categoryForecasts: catForecasts,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }
}

final predictionProvider = StateNotifierProvider<PredictionNotifier, PredictionState>((ref) {
  return PredictionNotifier();
});
