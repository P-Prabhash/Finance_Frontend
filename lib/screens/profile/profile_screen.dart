import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../layouts/responsive_layout.dart';
import '../../providers/auth_provider.dart';
import '../../routes/route_names.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _notificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    Widget content = Column(
      children: [
        // Full-Width Horizontal Profile Card (Matching Frame 5)
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border, width: 0.8),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: AppColors.primaryPurple.withOpacity(0.15),
                child: Text(
                  (user?.fullName.isNotEmpty == true) ? user!.fullName.substring(0, 1).toUpperCase() : 'U',
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.primaryPurple),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.fullName ?? 'User',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryText),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user?.email ?? '',
                      style: const TextStyle(fontSize: 12, color: AppColors.secondaryText),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: AppColors.primaryPurple, size: 22),
                onPressed: () => context.go(RouteNames.editProfile),
                tooltip: 'Edit Profile',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Settings Action List Cards
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border, width: 0.8),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline, color: AppColors.primaryPurple, size: 22),
                  title: const Text('Edit Profile', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  trailing: const Icon(Icons.chevron_right, size: 20, color: AppColors.secondaryText),
                  onTap: () => context.go(RouteNames.editProfile),
                ),
                const Divider(height: 1, color: AppColors.border),
                ListTile(
                  leading: const Icon(Icons.lock_outline, color: AppColors.primaryPurple, size: 22),
                  title: const Text('Change Password', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  trailing: const Icon(Icons.chevron_right, size: 20, color: AppColors.secondaryText),
                  onTap: () => context.go(RouteNames.changePassword),
                ),
                const Divider(height: 1, color: AppColors.border),
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_outlined, color: AppColors.primaryPurple, size: 22),
                  title: const Text('Notifications', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  activeColor: AppColors.primaryPurple,
                  value: _notificationsEnabled,
                  onChanged: (val) => setState(() => _notificationsEnabled = val),
                ),
                const Divider(height: 1, color: AppColors.border),
                ListTile(
                  leading: const Icon(Icons.settings_outlined, color: AppColors.primaryPurple, size: 22),
                  title: const Text('App Settings', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  trailing: const Icon(Icons.chevron_right, size: 20, color: AppColors.secondaryText),
                  onTap: () => context.go(RouteNames.editProfile),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Separate Outlined Red Logout Action Button
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.expense,
            side: const BorderSide(color: AppColors.expense, width: 1.2),
            minimumSize: const Size(double.infinity, 48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          icon: const Icon(Icons.logout_rounded, size: 20),
          label: const Text('Logout', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          onPressed: () async {
            await ref.read(authProvider.notifier).logout();
            if (context.mounted) {
              context.go(RouteNames.login);
            }
          },
        ),
      ],
    );

    return ResponsiveLayout(
      title: 'Profile & Settings',
      currentRoute: RouteNames.profile,
      body: content,
    );
  }
}
