import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/constants/app_colors.dart';
import '../providers/auth_provider.dart';
import '../providers/socket_provider.dart';
import '../routes/route_names.dart';
import '../widgets/navigation/app_sidebar.dart';
import '../widgets/navigation/app_topbar.dart';

final sidebarCollapsedProvider = StateProvider<bool>((ref) => false);

class WebLayout extends ConsumerWidget {
  final String title;
  final String currentRoute;
  final Widget child;

  const WebLayout({
    super.key,
    required this.title,
    required this.currentRoute,
    required this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Active real-time Socket.IO listener initialization
    ref.watch(socketProvider);

    final isCollapsed = ref.watch(sidebarCollapsedProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          AppSidebar(
            currentRoute: currentRoute,
            isCollapsed: isCollapsed,
            onToggleCollapse: () {
              ref.read(sidebarCollapsedProvider.notifier).state = !isCollapsed;
            },
            onLogout: () async {
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) {
                context.go(RouteNames.login);
              }
            },
          ),
          Expanded(
            child: Column(
              children: [
                AppTopbar(
                  title: title,
                  isCollapsed: isCollapsed,
                  onToggleSidebar: () {
                    ref.read(sidebarCollapsedProvider.notifier).state = !isCollapsed;
                  },
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24.0),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1400),
                        child: child,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
