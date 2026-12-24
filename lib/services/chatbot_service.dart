import '../config/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../models/chat_message_model.dart';

class ChatbotService {
  final ApiClient _apiClient = ApiClient();

  Future<ChatMessageModel> sendMessage(String message) async {
    final response = await _apiClient.post(
      ApiEndpoints.chatbotMessage,
      data: {'message': message},
    );
    return ChatMessageModel.fromJson(response['data'] ?? {});
  }

  Future<List<ChatMessageModel>> getHistory() async {
    final response = await _apiClient.get(ApiEndpoints.chatbotHistory);
    if (response['data'] != null && response['data'] is List) {
      return (response['data'] as List)
          .map((item) => ChatMessageModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<void> deleteHistory() async {
    await _apiClient.delete(ApiEndpoints.chatbotHistory);
  }
}
