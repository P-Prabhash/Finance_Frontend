import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/constants/app_colors.dart';
import '../providers/auth_provider.dart';
import '../providers/socket_provider.dart';
import '../routes/route_names.dart';
import '../widgets/navigation/app_sidebar.dart';
import '../widgets/navigation/bottom_navigation.dart';
import '../widgets/navigation/mobile_topbar.dart';

class MobileLayout extends ConsumerStatefulWidget {
  final String title;
  final String currentRoute;
  final Widget child;

  const MobileLayout({
    super.key,
    required this.title,
    required this.currentRoute,
    required this.child,
  });

  bool _isSecondaryRoute() {
    return currentRoute == RouteNames.barcodeScanner ||
        currentRoute == RouteNames.receiptCamera ||
        currentRoute == RouteNames.addTransaction ||
        currentRoute == RouteNames.scannedProduct ||
        currentRoute == RouteNames.registerProduct ||
        currentRoute == RouteNames.createBudget ||
        currentRoute == RouteNames.editProfile ||
        currentRoute == RouteNames.changePassword ||
        currentRoute == RouteNames.reportPreview ||
        currentRoute.startsWith(RouteNames.editTransaction) ||
        currentRoute.startsWith(RouteNames.extractedTransactions) ||
        currentRoute.startsWith(RouteNames.documentProcessing);
  }

  @override
  ConsumerState<MobileLayout> createState() => _MobileLayoutState();
}

class _MobileLayoutState extends ConsumerState<MobileLayout> {
  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final currentRoute = widget.currentRoute;
    final child = widget.child;
    final title = widget.title;
    // Active real-time Socket.IO listener initialization
    ref.watch(socketProvider);

    final isSecondary = widget._isSecondaryRoute();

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
      body: SafeArea(top: kIsWeb,child: child),
      bottomNavigationBar: isSecondary ? null : CustomBottomNavigation(currentRoute: currentRoute),
    );
  }
}
