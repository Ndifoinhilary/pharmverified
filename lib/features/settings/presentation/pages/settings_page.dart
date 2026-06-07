import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../shared/widgets/app_bottom_nav_bar.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: () {},
        ),
        title:
            Text(AppStrings.settingsTitle, style: AppTextStyles.headlineMedium),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppDimensions.spaceMD),
        children: const [
          _SettingsSection(
            title: 'Account',
            items: [
              _SettingsTile(
                icon: Icons.person_outline_rounded,
                label: 'Profile',
              ),
              _SettingsTile(
                icon: Icons.notifications_outlined,
                label: 'Notifications',
              ),
            ],
          ),
          SizedBox(height: AppDimensions.spaceMD),
          _SettingsSection(
            title: 'App',
            items: [
              _SettingsTile(
                icon: Icons.language_rounded,
                label: 'Language',
              ),
              _SettingsTile(
                icon: Icons.privacy_tip_outlined,
                label: 'Privacy Policy',
              ),
              _SettingsTile(
                icon: Icons.info_outline_rounded,
                label: 'About VeriPharma',
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNavBar(
        currentTab: BottomNavTab.settings,
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<_SettingsTile> items;

  const _SettingsSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: AppDimensions.spaceXS,
            bottom: AppDimensions.spaceSM,
          ),
          child: Text(
            title,
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textSecondary,
              letterSpacing: 0.8,
            ),
          ),
        ),
        Card(
          child: Column(
            children: [
              for (int i = 0; i < items.length; i++) ...[
                items[i],
                if (i < items.length - 1)
                  const Divider(
                    height: 1,
                    indent: AppDimensions.spaceLG + AppDimensions.iconMD,
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SettingsTile({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary, size: AppDimensions.iconMD),
      title: Text(label, style: AppTextStyles.bodyLarge),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.neutral,
      ),
      onTap: () {},
    );
  }
}
