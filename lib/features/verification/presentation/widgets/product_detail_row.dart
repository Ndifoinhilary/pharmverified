import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_text_styles.dart';

class ProductDetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool showDivider;
  final Widget? valueWidget;

  const ProductDetailRow({
    super.key,
    required this.label,
    required this.value,
    this.showDivider = true,
    this.valueWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppDimensions.spaceMD,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 4,
                child: Text(
                  label,
                  style: AppTextStyles.bodyMedium,
                ),
              ),
              Expanded(
                flex: 5,
                child: valueWidget ??
                    Text(
                      value,
                      style: AppTextStyles.titleMedium,
                      textAlign: TextAlign.end,
                    ),
              ),
            ],
          ),
        ),
        if (showDivider)
          const Divider(
            height: 1,
            thickness: 1,
            color: AppColors.divider,
          ),
      ],
    );
  }
}

class BatchNumberChip extends StatelessWidget {
  final String batchNumber;

  const BatchNumberChip({super.key, required this.batchNumber});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spaceSM,
          vertical: AppDimensions.spaceXS,
        ),
        decoration: BoxDecoration(
          color: AppColors.batchChip,
          borderRadius: BorderRadius.circular(AppDimensions.radiusSM),
        ),
        child: Text(
          batchNumber,
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.batchChipText,
            fontFamily: 'monospace',
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}

class SupplyChainStatusValue extends StatelessWidget {
  final String status;
  final String? detail;

  const SupplyChainStatusValue({
    super.key,
    required this.status,
    this.detail,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          status,
          style: AppTextStyles.titleMedium.copyWith(
            color: AppColors.secondary,
          ),
          textAlign: TextAlign.end,
        ),
        if (detail != null) ...[
          const SizedBox(height: 2),
          Text(
            detail!,
            style: AppTextStyles.bodySmall,
            textAlign: TextAlign.end,
          ),
        ],
      ],
    );
  }
}
