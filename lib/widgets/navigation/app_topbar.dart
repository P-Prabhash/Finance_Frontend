import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_sizes.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../routes/route_names.dart';

class AppTopbar extends ConsumerWidget implements PreferredSizeWidget {
  final String title;
  final bool isCollapsed;
  final VoidCallback onToggleSidebar;

  const AppTopbar({
    super.key,
    required this.title,
    required this.isCollapsed,
    required this.onToggleSidebar,
  });

  @override
  Size get preferredSize => const Size.fromHeight(AppSizes.topbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final notificationState = ref.watch(notificationProvider);
    final user = authState.user;

    return Container(
      height: AppSizes.topbarHeight,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: Color(0xFF131743),
        border: Border(bottom: BorderSide(color: Color(0xFF1E2356), width: 1)),
      ),
      child: Row(
        children: [
          // Sidebar Toggle Button
          IconButton(
            icon: Icon(
              isCollapsed ? Icons.menu_rounded : Icons.menu_open_rounded,
              color: Colors.white,
            ),
            onPressed: onToggleSidebar,
            tooltip: isCollapsed ? 'Expand Sidebar' : 'Collapse Sidebar',
          ),
          const SizedBox(width: 8),

          // Screen Title
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: -0.2,
            ),
          ),

          const Spacer(),

          // Notification Bell Icon with Red Counter Badge
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none_rounded, color: Color(0xFF94A3B8), size: 22),
                onPressed: () => context.go(RouteNames.notifications),
                tooltip: 'Notifications',
              ),
              if (notificationState.unreadCount > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Color(0xFFEF4444),
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    child: Text(
                      '${notificationState.unreadCount}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),

          // User Profile Dropdown Pill
          PopupMenuButton<String>(
            onSelected: (val) async {
              if (val == 'profile') {
                context.go(RouteNames.profile);
              } else if (val == 'logout') {
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) {
                  context.go(RouteNames.login);
                }
              }
            },
            itemBuilder: (ctx) => [
              PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: const [
                    Icon(Icons.person_outline, size: 18, color: Color(0xFF475569)),
                    SizedBox(width: 10),
                    Text('Profile & Settings', style: TextStyle(fontSize: 13, color: Color(0xFF0F172A))),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: const [
                    Icon(Icons.logout, size: 18, color: Color(0xFFEF4444)),
                    SizedBox(width: 10),
                    Text('Logout', style: TextStyle(fontSize: 13, color: Color(0xFFEF4444), fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFF1E2356),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF282E6E)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 15,
                    backgroundColor: const Color(0xFF7222E5),
                    child: Text(
                      (user?.fullName.isNotEmpty == true)
                          ? user!.fullName.substring(0, 1).toUpperCase()
                          : 'U',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    user?.fullName ?? 'User',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const Icon(Icons.arrow_drop_down, color: Color(0xFF94A3B8), size: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
