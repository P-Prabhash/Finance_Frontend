import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/responsive_helper.dart';
import '../../layouts/responsive_layout.dart';
import '../../providers/notification_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/loading_indicator.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationProvider);
    final notifier = ref.read(notificationProvider.notifier);
    final isDesktop = ResponsiveHelper.isDesktop(context);

    if (state.isLoading) {
      return const ResponsiveLayout(
        title: 'Notifications',
        currentRoute: RouteNames.notifications,
        body: LoadingIndicator(message: 'Loading notifications...'),
      );
    }

    Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (isDesktop)
              const Text(
                'Notifications',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              )
            else
              const Spacer(),
            if (state.notifications.isNotEmpty)
              TextButton(
                onPressed: () => notifier.markAllAsRead(),
                child: const Text('Mark All as Read', style: TextStyle(fontSize: 12)),
              ),
          ],
        ),
        const SizedBox(height: 12),

        if (state.notifications.isEmpty)
          const EmptyState(
            title: 'No notifications',
            message: 'You have no new alerts or notifications at this time.',
            icon: Icons.notifications_none_outlined,
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: state.notifications.length,
            itemBuilder: (ctx, idx) {
              final notif = state.notifications[idx];
              final date = DateFormatter.parseApiDate(notif.createdAt);

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: notif.isRead ? Colors.white : AppColors.primaryPurple.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primaryPurple.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.notifications_active_outlined, color: AppColors.primaryPurple, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(notif.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(height: 2),
                          Text(notif.message, style: const TextStyle(fontSize: 12, color: AppColors.secondaryText)),
                          const SizedBox(height: 4),
                          Text(DateFormatter.formatRelative(date), style: const TextStyle(fontSize: 10, color: AppColors.secondaryText)),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );

    return ResponsiveLayout(
      title: 'Notifications',
      currentRoute: RouteNames.notifications,
      body: content,
    );
  }
}
