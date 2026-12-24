import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../routes/route_names.dart';

class AppSidebar extends ConsumerWidget {
  final String currentRoute;
  final bool isCollapsed;
  final VoidCallback onToggleCollapse;
  final VoidCallback onLogout;

  const AppSidebar({
    super.key,
    required this.currentRoute,
    required this.isCollapsed,
    required this.onToggleCollapse,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final double width = isCollapsed ? 70.0 : 280.0;

    return Container(
      width: width,
      color: AppColors.sidebarBackground, // #171B49
      child: SafeArea(
        child: Column(
          children: [
            // Drawer Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Color(0xFF1E2356), width: 1)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/logo.png',
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                        errorBuilder: (ctx, err, stack) => Container(
                          width: 40,
                          height: 40,
                          color: AppColors.primaryPurple,
                          child: const Icon(Icons.account_balance_wallet_rounded, color: Colors.white, size: 22),
                        ),
                      ),
                    ),
                  ),
                  if (!isCollapsed) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Finance Tracker',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user?.fullName ?? 'User',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (user?.email != null)
                            Text(
                              user!.email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 11,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Menu Items List (Scrollable)
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                physics: const ClampingScrollPhysics(),
                children: [
                  _SidebarItem(
                    icon: Icons.grid_view_rounded,
                    title: 'Dashboard',
                    route: RouteNames.dashboard,
                    currentRoute: currentRoute,
                    isCollapsed: isCollapsed,
                  ),
                  _SidebarItem(
                    icon: Icons.swap_horiz_rounded,
                    title: 'Transactions',
                    route: RouteNames.transactions,
                    currentRoute: currentRoute,
                    isCollapsed: isCollapsed,
                  ),
                  _SidebarItem(
                    icon: Icons.qr_code_scanner_rounded,
                    title: 'Barcode Scanner',
                    route: RouteNames.barcodeScanner,
                    currentRoute: currentRoute,
                    isCollapsed: isCollapsed,
                  ),
                  _SidebarItem(
                    icon: Icons.upload_file_rounded,
                    title: 'Upload Documents',
                    route: RouteNames.uploadDocument,
                    currentRoute: currentRoute,
                    isCollapsed: isCollapsed,
                  ),
                  _SidebarItem(
                    icon: Icons.pie_chart_rounded,
                    title: 'Analytics',
                    route: RouteNames.analytics,
                    currentRoute: currentRoute,
                    isCollapsed: isCollapsed,
                  ),
                  _SidebarItem(
                    icon: Icons.account_balance_rounded,
                    title: 'Budget Management',
                    route: RouteNames.budgets,
                    currentRoute: currentRoute,
                    isCollapsed: isCollapsed,
                  ),
                  _SidebarItem(
                    icon: Icons.auto_graph_rounded,
                    title: 'Expense Prediction',
                    route: RouteNames.predictions,
                    currentRoute: currentRoute,
                    isCollapsed: isCollapsed,
                  ),
                  _SidebarItem(
                    icon: Icons.psychology_rounded,
                    title: 'AI Financial Assistant',
                    route: RouteNames.chatbot,
                    currentRoute: currentRoute,
                    isCollapsed: isCollapsed,
                  ),
                  _SidebarItem(
                    icon: Icons.assessment_rounded,
                    title: 'Reports',
                    route: RouteNames.reports,
                    currentRoute: currentRoute,
                    isCollapsed: isCollapsed,
                  ),
                  _SidebarItem(
                    icon: Icons.person_rounded,
                    title: 'Profile',
                    route: RouteNames.profile,
                    currentRoute: currentRoute,
                    isCollapsed: isCollapsed,
                  ),
                ],
              ),
            ),

            const Divider(color: Color(0xFF1E2356), height: 1),

            // Bottom Logout Button
            Padding(
              padding: const EdgeInsets.all(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  if (Scaffold.maybeOf(context)?.isDrawerOpen ?? false) {
                    Navigator.of(context).pop();
                  }
                  onLogout();
                },
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: isCollapsed ? 6 : 14),
                  child: Row(
                    mainAxisAlignment: isCollapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
                    children: [
                      const Icon(Icons.logout_rounded, color: AppColors.expense, size: 20),
                      if (!isCollapsed) ...[
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Logout',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.expense,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String route;
  final String currentRoute;
  final bool isCollapsed;

  const _SidebarItem({
    required this.icon,
    required this.title,
    required this.route,
    required this.currentRoute,
    required this.isCollapsed,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSelected = currentRoute == route;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () {
            if (Scaffold.maybeOf(context)?.isDrawerOpen ?? false) {
              Navigator.of(context).pop();
            }
            if (!isSelected) {
              context.go(route);
            }
          },
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 12, horizontal: isCollapsed ? 6 : 14),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primaryPurple : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: isCollapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
              children: [
                Icon(
                  icon,
                  color: isSelected ? Colors.white : const Color(0xFF94A3B8),
                  size: 20,
                ),
                if (!isCollapsed) ...[
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      title,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: TextStyle(
                        color: isSelected ? Colors.white : const Color(0xFF94A3B8),
                        fontSize: 14,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
