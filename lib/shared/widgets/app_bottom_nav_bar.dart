import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/router/app_router.dart';

enum BottomNavTab { scan, history, alerts, settings }

class AppBottomNavBar extends StatelessWidget {
  final BottomNavTab currentTab;

  const AppBottomNavBar({super.key, required this.currentTab});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.divider, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              _NavItem(
                icon: Icons.qr_code_scanner_rounded,
                label: AppStrings.navScan,
                isActive: currentTab == BottomNavTab.scan,
                onTap: () => context.go(AppRoutes.landing),
              ),
              _NavItem(
                icon: Icons.history_rounded,
                label: AppStrings.navHistory,
                isActive: currentTab == BottomNavTab.history,
                onTap: () => context.go(AppRoutes.history),
              ),
              _NavItem(
                icon: Icons.warning_amber_rounded,
                label: AppStrings.navAlerts,
                isActive: currentTab == BottomNavTab.alerts,
                onTap: () => context.go(AppRoutes.alerts),
              ),
              _NavItem(
                icon: Icons.settings_rounded,
                label: AppStrings.navSettings,
                isActive: currentTab == BottomNavTab.settings,
                onTap: () => context.go(AppRoutes.settings),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 32,
              decoration: isActive
                  ? BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(16),
                    )
                  : null,
              child: Icon(
                icon,
                size: 22,
                color: isActive ? AppColors.white : AppColors.neutral,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight:
                    isActive ? FontWeight.w600 : FontWeight.normal,
                color: isActive ? AppColors.primary : AppColors.neutral,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
