import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/storage/secure_storage.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';

class NotificationState {
  final bool isLoading;
  final List<NotificationModel> notifications;
  final String? errorMessage;

  NotificationState({
    required this.isLoading,
    required this.notifications,
    this.errorMessage,
  });

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  NotificationState copyWith({
    bool? isLoading,
    List<NotificationModel>? notifications,
    String? errorMessage,
  }) {
    return NotificationState(
      isLoading: isLoading ?? this.isLoading,
      notifications: notifications ?? this.notifications,
      errorMessage: errorMessage,
    );
  }
}

class NotificationNotifier extends StateNotifier<NotificationState> {
  final NotificationService _service = NotificationService();
  final SecureStorageService _storage = SecureStorageService();

  NotificationNotifier()
      : super(NotificationState(
          isLoading: true,
          notifications: [],
        )) {
    fetchNotifications();
  }

  Future<void> fetchNotifications() async {
    final token = await _storage.getAccessToken();
    if (token == null || token.isEmpty) {
      state = state.copyWith(isLoading: false);
      return;
    }

    try {
      final notifs = await _service.getNotifications();
      state = state.copyWith(isLoading: false, notifications: notifs);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> markAsRead(int id) async {
    try {
      await _service.markAsRead(id);
      fetchNotifications();
    } catch (_) {}
  }

  Future<void> markAllAsRead() async {
    try {
      await _service.markAllAsRead();
      fetchNotifications();
    } catch (_) {}
  }
}

final notificationProvider = StateNotifierProvider<NotificationNotifier, NotificationState>((ref) {
  return NotificationNotifier();
});
