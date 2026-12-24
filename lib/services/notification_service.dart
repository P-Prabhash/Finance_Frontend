import '../config/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../models/notification_model.dart';

class NotificationService {
  final ApiClient _apiClient = ApiClient();

  Future<List<NotificationModel>> getNotifications() async {
    final response = await _apiClient.get(ApiEndpoints.notifications);
    if (response['data'] != null && response['data'] is List) {
      return (response['data'] as List)
          .map((item) => NotificationModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<NotificationModel> markAsRead(int id) async {
    final response = await _apiClient.put('${ApiEndpoints.notifications}/$id/read');
    return NotificationModel.fromJson(response['data']);
  }

  Future<void> markAllAsRead() async {
    await _apiClient.put('${ApiEndpoints.notifications}/read-all');
  }
}
