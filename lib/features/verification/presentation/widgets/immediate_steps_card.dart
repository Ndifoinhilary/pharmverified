import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_text_styles.dart';

class ImmediateStepsCard extends StatelessWidget {
  const ImmediateStepsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.spaceMD),
      decoration: BoxDecoration(
        color: AppColors.errorBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.immediateSteps,
            style: AppTextStyles.titleMedium.copyWith(
              color: AppColors.error,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceMD),
          _StepItem(
            icon: Icons.inventory_2_outlined,
            text: AppStrings.step1,
          ),
          const SizedBox(height: AppDimensions.spaceSM),
          _StepItem(
            icon: Icons.flag_outlined,
            text: AppStrings.step2,
          ),
          const SizedBox(height: AppDimensions.spaceSM),
          _StepItem(
            icon: Icons.local_pharmacy_outlined,
            text: AppStrings.step3,
          ),
        ],
      ),
    );
  }
}

class _StepItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _StepItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.error),
        const SizedBox(width: AppDimensions.spaceSM),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
