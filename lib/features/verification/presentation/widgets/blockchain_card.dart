import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../domain/entities/verification_result_entity.dart';

class BlockchainCard extends StatelessWidget {
  final BlockchainProofEntity proof;

  const BlockchainCard({super.key, required this.proof});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.spaceMD),
      decoration: BoxDecoration(
        color: AppColors.blockchainCard,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.1),
              borderRadius:
                  BorderRadius.circular(AppDimensions.radiusMD),
            ),
            child: const Icon(
              Icons.qr_code_2_rounded,
              color: AppColors.white,
              size: AppDimensions.iconMD,
            ),
          ),
          const SizedBox(width: AppDimensions.spaceMD),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.verifiedOnBlockchain,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.white.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  proof.shortHash,
                  style: AppTextStyles.monospace.copyWith(
                    color: AppColors.secondary,
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceSM),
                GestureDetector(
                  onTap: () => launchUrl(Uri.parse(proof.explorerUrl)),
                  child: Row(
                    children: [
                      Text(
                        AppStrings.viewImmutableProof,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.secondary,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.secondary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.open_in_new_rounded,
                        size: 14,
                        color: AppColors.secondary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Opacity(
            opacity: 0.06,
            child: Icon(
              Icons.grain_rounded,
              color: AppColors.white,
              size: AppDimensions.iconXXL,
            ),
          ),
        ],
      ),
    );
  }
}
