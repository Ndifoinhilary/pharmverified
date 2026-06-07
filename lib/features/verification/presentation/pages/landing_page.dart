import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/app_logo.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../widgets/batch_number_bottom_sheet.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.horizontalPadding,
          ),
          child: Column(
            children: [
              const SizedBox(height: AppDimensions.spaceXXL),
              const AppLogo(size: AppDimensions.logoSize),
              const SizedBox(height: AppDimensions.spaceMD),
              Text(
                AppStrings.appName,
                style: AppTextStyles.headlineLarge.copyWith(
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: AppDimensions.spaceSM),
              Text(
                AppStrings.tagline,
                style: AppTextStyles.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimensions.spaceXL),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.successBackground,
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusXL),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimensions.spaceMD),
                    child: Image.asset(
                      AppAssets.welcomeImage,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppDimensions.spaceXL),
              AppPrimaryButton(
                label: AppStrings.scanQrCode,
                icon: Icons.qr_code_scanner_rounded,
                onPressed: () => context.push(AppRoutes.scan),
              ),
              const SizedBox(height: AppDimensions.spaceMD),
              TextButton(
                onPressed: () => BatchNumberBottomSheet.show(context),
                child: Text(
                  AppStrings.enterBatchManually,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.primary,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: AppDimensions.spaceMD),
              Text(
                AppStrings.protectedBy,
                style: AppTextStyles.caption,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimensions.spaceMD),
            ],
          ),
        ),
      ),
    );
  }
}
