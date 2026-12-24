import 'package:flutter/material.dart';
import '../../core/utils/responsive_helper.dart';
import '../../layouts/responsive_layout.dart';
import '../../routes/route_names.dart';
import 'mobile_dashboard.dart';
import 'web_dashboard.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper.isDesktop(context);

    return ResponsiveLayout(
      title: 'Dashboard',
      currentRoute: RouteNames.dashboard,
      body: isDesktop ? const WebDashboard() : const MobileDashboard(),
    );
  }
}
