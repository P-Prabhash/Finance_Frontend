import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../routes/route_names.dart';

class CustomBottomNavigation extends StatelessWidget {
  final String currentRoute;

  const CustomBottomNavigation({
    super.key,
    required this.currentRoute,
  });

  int? _getIndex() {
    switch (currentRoute) {
      case RouteNames.dashboard:
        return 0;
      case RouteNames.transactions:
        return 1;
      case RouteNames.analytics:
        return 2;
      case RouteNames.chatbot:
        return 3;
      case RouteNames.profile:
        return 4;
      default:
        return null;
    }
  }

  void _onTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go(RouteNames.dashboard);
        break;
      case 1:
        context.go(RouteNames.transactions);
        break;
      case 2:
        context.go(RouteNames.analytics);
        break;
      case 3:
        context.go(RouteNames.chatbot);
        break;
      case 4:
        context.go(RouteNames.profile);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final int? selectedIndex = _getIndex();

    return Container(
      height: 64.0,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border, width: 0.8)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _BottomNavItem(
            icon: Icons.home_rounded,
            label: 'Home',
            isSelected: selectedIndex == 0,
            onTap: () => _onTap(context, 0),
          ),
          _BottomNavItem(
            icon: Icons.swap_horiz_rounded,
            label: 'Transactions',
            isSelected: selectedIndex == 1,
            onTap: () => _onTap(context, 1),
          ),
          _BottomNavItem(
            icon: Icons.pie_chart_rounded,
            label: 'Analytics',
            isSelected: selectedIndex == 2,
            onTap: () => _onTap(context, 2),
          ),
          _BottomNavItem(
            icon: Icons.chat_bubble_rounded,
            label: 'AI Chat',
            isSelected: selectedIndex == 3,
            onTap: () => _onTap(context, 3),
          ),
          _BottomNavItem(
            icon: Icons.person_rounded,
            label: 'Profile',
            isSelected: selectedIndex == 4,
            onTap: () => _onTap(context, 4),
          ),
        ],
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _BottomNavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryPurple.withOpacity(0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 22,
                color: isSelected ? AppColors.primaryPurple : AppColors.secondaryText,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? AppColors.primaryPurple : AppColors.secondaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
