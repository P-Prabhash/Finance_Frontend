import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/socket_service.dart';
import 'dashboard_provider.dart';
import 'transaction_provider.dart';
import 'analytics_provider.dart';
import 'budget_provider.dart';
import 'notification_provider.dart';

class SocketNotifier {
  final SocketService _socketService = SocketService();
  final Ref ref;

  SocketNotifier(this.ref) {
    _initSocket();
  }

  void _initSocket() {
    _socketService.addEventListener((event, data) {
      switch (event) {
        case 'transaction_created':
        case 'transaction_updated':
        case 'transaction_deleted':
          ref.read(transactionProvider.notifier).fetchTransactions();
          ref.read(dashboardProvider.notifier).refresh();
          ref.read(analyticsProvider.notifier).fetchAllAnalytics();
          break;

        case 'dashboard_updated':
          ref.read(dashboardProvider.notifier).refresh();
          break;

        case 'budget_updated':
        case 'budget_alert':
          ref.read(budgetProvider.notifier).fetchBudgets();
          ref.read(dashboardProvider.notifier).refresh();
          break;

        case 'notification_created':
          ref.read(notificationProvider.notifier).fetchNotifications();
          break;
      }
    });
  }

  void connect() {
    _socketService.connect();
  }

  void disconnect() {
    _socketService.disconnect();
  }
}

final socketProvider = Provider<SocketNotifier>((ref) {
  final notifier = SocketNotifier(ref);
  notifier.connect();
  ref.onDispose(() => notifier.disconnect());
  return notifier;
});
