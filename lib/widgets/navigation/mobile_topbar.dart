import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../routes/route_names.dart';

class MobileTopbar extends ConsumerWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback onOpenDrawer;

  const MobileTopbar({
    super.key,
    required this.title,
    required this.onOpenDrawer,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kIsWeb ? 56 : 60);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final notificationState = ref.watch(notificationProvider);
    final user = authState.user;

    final toolbar = Container(
      height: preferredSize.height,
      padding: const EdgeInsets.symmetric(horizontal: kIsWeb ? 12 : 16),
      decoration: const BoxDecoration(
        color: AppColors.sidebarBackground, // #171B49
        border: Border(bottom: BorderSide(color: Color(0xFF1E2356), width: 1)),
      ),
      child: Row(
        children: [
          // Left: Hamburger Menu Icon
          InkWell(
            onTap: onOpenDrawer,
            borderRadius: BorderRadius.circular(24),
            child: const Padding(
              padding: EdgeInsets.all(8.0),
              child: Icon(Icons.menu_rounded, color: Colors.white, size: 22),
            ),
          ),
          const SizedBox(width: 4),

          // Next: Application Logo with White Outer Border
          Container(
            padding: const EdgeInsets.all(1.5),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/logo.png',
                width: 32,
                height: 32,
                fit: BoxFit.cover,
                errorBuilder: (ctx, err, stack) => Container(
                  width: 32,
                  height: 32,
                  color: AppColors.primaryPurple,
                  child: const Icon(Icons.account_balance_wallet_rounded, color: Colors.white, size: 18),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),

          // Center-Left: Current Page Title
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.2,
              ),
            ),
          ),

          // Right: Notification Bell with Unread Counter Badge
          Stack(
            clipBehavior: Clip.none,
            children: [
              InkWell(
                onTap: () => context.go(RouteNames.notifications),
                borderRadius: BorderRadius.circular(24),
                child: const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Icon(Icons.notifications_outlined, color: Colors.white, size: 22),
                ),
              ),
              if (notificationState.unreadCount > 0)
                Positioned(
                  right: 4,
                  top: 4,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      color: AppColors.expense,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(minWidth: 15, minHeight: 15),
                    child: Text(
                      '${notificationState.unreadCount}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 6),

          // Far Right: Small Circular User Profile Avatar
          InkWell(
            onTap: () => context.go(RouteNames.profile),
            borderRadius: BorderRadius.circular(20),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.primaryPurple,
              child: Text(
                (user?.fullName.isNotEmpty == true)
                    ? user!.fullName.substring(0, 1).toUpperCase()
                    : 'U',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
    if (kIsWeb) return toolbar;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
      child: ColoredBox(
        color: AppColors.sidebarBackground,
        child: SafeArea(bottom: false, child: toolbar),
      ),
    );
  }
}
