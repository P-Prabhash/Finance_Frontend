import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_colors.dart';
import '../core/utils/responsive_helper.dart';
import '../providers/auth_provider.dart';
import '../providers/socket_provider.dart';
import '../routes/route_names.dart';
import '../widgets/navigation/app_sidebar.dart';
import '../widgets/navigation/app_topbar.dart';
import '../widgets/navigation/bottom_navigation.dart';
import '../widgets/navigation/mobile_topbar.dart';

final sidebarCollapsedProvider = StateProvider<bool>((ref) => false);

String _getRouteTitle(String route) {
  if (route == RouteNames.dashboard) return 'Dashboard';
  if (route == RouteNames.transactions) return 'Transactions';
  if (route == RouteNames.addTransaction) return 'Add Transaction';
  if (route.startsWith(RouteNames.editTransaction)) return 'Edit Transaction';
  if (route.startsWith(RouteNames.transactions) && route != RouteNames.transactions) return 'Transaction Details';
  if (route == RouteNames.barcodeScanner) return 'Barcode Scanner';
  if (route == RouteNames.scannedProduct) return 'Scanned Product';
  if (route == RouteNames.registerProduct) return 'Register Product';
  if (route == RouteNames.receiptCamera) return 'Scan Receipt';
  if (route == RouteNames.uploadDocument) return 'Upload Document';
  if (route.startsWith(RouteNames.documentProcessing)) return 'Document Processing';
  if (route.startsWith(RouteNames.extractedTransactions)) return 'Extracted Transactions';
  if (route == RouteNames.documentHistory) return 'Document History';
  if (route == RouteNames.analytics) return 'Analytics';
  if (route == RouteNames.budgets) return 'Budget Management';
  if (route == RouteNames.createBudget) return 'Create Budget';
  if (route == RouteNames.predictions) return 'Expense Prediction';
  if (route == RouteNames.chatbot) return 'AI Financial Assistant';
  if (route == RouteNames.reports) return 'Reports';
  if (route == RouteNames.reportPreview) return 'Report Preview';
  if (route == RouteNames.notifications) return 'Notifications';
  if (route == RouteNames.profile) return 'Profile & Settings';
  if (route == RouteNames.editProfile) return 'Edit Profile';
  if (route == RouteNames.changePassword) return 'Change Password';
  return 'Finance Tracker';
}

bool _isSecondaryRoute(String route) {
  return route == RouteNames.barcodeScanner ||
      route == RouteNames.receiptCamera ||
      route == RouteNames.addTransaction ||
      route == RouteNames.scannedProduct ||
      route == RouteNames.registerProduct ||
      route == RouteNames.createBudget ||
      route == RouteNames.editProfile ||
      route == RouteNames.changePassword ||
      route == RouteNames.reportPreview ||
      route.startsWith(RouteNames.editTransaction) ||
      route.startsWith(RouteNames.extractedTransactions) ||
      route.startsWith(RouteNames.documentProcessing);
}

class AppShell extends ConsumerStatefulWidget {
  final String currentRoute;
  final Widget child;

  const AppShell({
    super.key,
    required this.currentRoute,
    required this.child,
  });

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final currentRoute = widget.currentRoute;
    final child = widget.child;

    // Keep Socket.IO connection active
    ref.watch(socketProvider);

    final title = _getRouteTitle(currentRoute);
    final isDesktop = ResponsiveHelper.isDesktop(context);

    if (isDesktop) {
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
                      physics: const ClampingScrollPhysics(),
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

    // Mobile / Tablet Layout
    final isSecondary = _isSecondaryRoute(currentRoute);

    PreferredSizeWidget topBar;

    if (isSecondary) {
      topBar = AppBar(
        toolbarHeight: kIsWeb ? null : 60,
        systemOverlayStyle: kIsWeb ? null : SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
        ),
        scrolledUnderElevation: kIsWeb ? null : 0,
        backgroundColor: AppColors.sidebarBackground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(RouteNames.dashboard);
            }
          },
        ),
        title: Text(
          title,
          maxLines: kIsWeb ? null : 1,
          overflow: kIsWeb ? null : TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    } else {
      topBar = MobileTopbar(
        title: title,
        onOpenDrawer: () {
          scaffoldKey.currentState?.openDrawer();
        },
      );
    }

    return Scaffold(
      key: scaffoldKey,
      backgroundColor: AppColors.background,
      appBar: topBar,
      drawer: isSecondary
          ? null
          : Drawer(
              width: 280,
              child: AppSidebar(
                currentRoute: currentRoute,
                isCollapsed: false,
                onToggleCollapse: () {},
                onLogout: () async {
                  if (scaffoldKey.currentState?.isDrawerOpen ?? false) {
                    Navigator.of(context).pop();
                  }
                  await ref.read(authProvider.notifier).logout();
                  if (context.mounted) {
                    context.go(RouteNames.login);
                  }
                },
              ),
            ),
      body: SafeArea(
        top: kIsWeb,
        child: child,
      ),
      bottomNavigationBar: isSecondary ? null : CustomBottomNavigation(currentRoute: currentRoute),
    );
  }
}
