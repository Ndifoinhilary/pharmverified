import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/app_bottom_nav_bar.dart';
import '../../../verification/domain/entities/verification_result_entity.dart';
import '../../../verification/presentation/providers/verification_provider.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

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
            Text(AppStrings.historyTitle, style: AppTextStyles.headlineMedium),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: Consumer<VerificationProvider>(
        builder: (context, provider, _) {
          final history = provider.scanHistory;
          if (history.isEmpty) {
            return _EmptyState(
              icon: Icons.history_rounded,
              title: AppStrings.noHistory,
              subtitle: AppStrings.noHistorySubtitle,
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppDimensions.spaceMD),
            itemCount: history.length,
            separatorBuilder: (_, __) =>
                const SizedBox(height: AppDimensions.spaceSM),
            itemBuilder: (context, index) {
              return _HistoryCard(
                result: history[index],
                onTap: () {
                  final result = history[index];
                  if (result.isGenuine) {
                    context.push(AppRoutes.result, extra: result);
                  } else {
                    context.push(AppRoutes.warning, extra: result);
                  }
                },
              );
            },
          );
        },
      ),
      bottomNavigationBar: const AppBottomNavBar(
        currentTab: BottomNavTab.history,
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final VerificationResultEntity result;
  final VoidCallback onTap;

  const _HistoryCard({required this.result, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isGenuine = result.isGenuine;
    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spaceMD,
          vertical: AppDimensions.spaceSM,
        ),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: isGenuine
                ? AppColors.successBackground
                : AppColors.errorBackground,
            shape: BoxShape.circle,
          ),
          child: Icon(
            isGenuine ? Icons.check_circle_rounded : Icons.warning_rounded,
            color: isGenuine ? AppColors.primary : AppColors.error,
            size: AppDimensions.iconMD,
          ),
        ),
        title: Text(
          result.medicine?.medicineName ?? result.scannedBatch,
          style: AppTextStyles.titleMedium,
        ),
        subtitle: Text(
          result.scannedBatch,
          style: AppTextStyles.bodySmall,
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              isGenuine ? 'Genuine' : 'Counterfeit',
              style: AppTextStyles.labelSmall.copyWith(
                color: isGenuine ? AppColors.primary : AppColors.error,
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.neutral, size: 20),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceXXL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: AppColors.neutral.withValues(alpha: 0.4)),
            const SizedBox(height: AppDimensions.spaceMD),
            Text(title, style: AppTextStyles.headlineSmall),
            const SizedBox(height: AppDimensions.spaceSM),
            Text(subtitle,
                style: AppTextStyles.bodyMedium,
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
