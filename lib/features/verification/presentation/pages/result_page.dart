import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/app_bottom_nav_bar.dart';
import '../../../../shared/widgets/app_logo.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../domain/entities/medicine_entity.dart';
import '../../domain/entities/verification_result_entity.dart';
import '../providers/verification_provider.dart';
import '../widgets/blockchain_card.dart';
import '../widgets/product_detail_row.dart';
import '../widgets/verified_badge_chip.dart';

class ResultPage extends StatelessWidget {
  final VerificationResultEntity result;

  const ResultPage({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final medicine = result.medicine;
    final proof = result.blockchainProof;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: () {},
        ),
        title: Text(AppStrings.appName,
            style: AppTextStyles.headlineMedium),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            if (result.isDuplicateScan)
              _DuplicateScanBanner(result: result)
            else
              _GenuineHeader(),
            Padding(
              padding: const EdgeInsets.all(AppDimensions.spaceMD),
              child: Column(
                children: [
                  if (medicine != null) _ProductDetailsCard(medicine: medicine),
                  const SizedBox(height: AppDimensions.spaceMD),
                  if (proof != null) BlockchainCard(proof: proof),
                  const SizedBox(height: AppDimensions.spaceLG),
                  AppPrimaryButton(
                    label: AppStrings.scanAnother,
                    icon: Icons.qr_code_scanner_rounded,
                    onPressed: () {
                      context.read<VerificationProvider>().reset();
                      context.go(AppRoutes.scan);
                    },
                  ),
                  const SizedBox(height: AppDimensions.spaceSM),
                  AppOutlinedButton(
                    label: AppStrings.reportProblem,
                    icon: Icons.flag_outlined,
                    onPressed: () => _submitReport(context),
                  ),
                  const SizedBox(height: AppDimensions.spaceMD),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(
        currentTab: BottomNavTab.scan,
      ),
    );
  }

  Future<void> _submitReport(BuildContext context) async {
    final provider = context.read<VerificationProvider>();
    final success = await provider.submitCounterfeitReport();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? AppStrings.reportSubmitted : AppStrings.reportFailed,
        ),
      ),
    );
  }
}

class _DuplicateScanBanner extends StatelessWidget {
  final VerificationResultEntity result;

  const _DuplicateScanBanner({required this.result});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: AppDimensions.spaceXL,
        horizontal: AppDimensions.horizontalPadding,
      ),
      color: AppColors.tertiary,
      child: Column(
        children: [
          Container(
            width: AppDimensions.logoSizeSM,
            height: AppDimensions.logoSizeSM,
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.warning_amber_rounded,
              color: AppColors.white,
              size: AppDimensions.iconXL,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceMD),
          Text(
            AppStrings.duplicateScanTitle,
            style: AppTextStyles.warningTitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimensions.spaceSM),
          Text(
            result.warningMessage ?? AppStrings.duplicateScanDescription,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.white.withValues(alpha: 0.9),
            ),
            textAlign: TextAlign.center,
          ),
          if (result.dispensedAtOrg != null) ...[
            const SizedBox(height: AppDimensions.spaceSM),
            Text(
              'Previously dispensed at: ${result.dispensedAtOrg}',
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.white.withValues(alpha: 0.8),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

class _GenuineHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: AppDimensions.spaceXL,
        horizontal: AppDimensions.horizontalPadding,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.successBackground, AppColors.primaryLight],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        children: [
          const AppLogo(size: AppDimensions.logoSize),
          const SizedBox(height: AppDimensions.spaceMD),
          Text(
            AppStrings.genuineMedicine,
            style: AppTextStyles.genuineTitle,
          ),
          const SizedBox(height: AppDimensions.spaceSM),
          Text(
            AppStrings.genuineDescription,
            style: AppTextStyles.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ProductDetailsCard extends StatelessWidget {
  final MedicineEntity medicine;

  const _ProductDetailsCard({required this.medicine});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceMD),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppStrings.productDetails,
                  style: AppTextStyles.headlineSmall,
                ),
                const VerifiedBadgeChip(),
              ],
            ),
            const SizedBox(height: AppDimensions.spaceSM),
            const Divider(),
            ProductDetailRow(
              label: AppStrings.medicineName,
              value: medicine.medicineName,
            ),
            ProductDetailRow(
              label: AppStrings.brand,
              value: medicine.brand,
            ),
            ProductDetailRow(
              label: AppStrings.batchNumber,
              value: medicine.batchNumber,
              valueWidget: BatchNumberChip(batchNumber: medicine.batchNumber),
            ),
            ProductDetailRow(
              label: AppStrings.manufacturer,
              value: medicine.manufacturer,
            ),
            ProductDetailRow(
              label: AppStrings.manufacturedDate,
              value: medicine.manufacturedDate,
            ),
            ProductDetailRow(
              label: AppStrings.expiryDate,
              value: medicine.expiryDate,
            ),
            ProductDetailRow(
              label: AppStrings.supplyChainStatus,
              value: medicine.supplyChainStatus,
              showDivider: false,
              valueWidget: SupplyChainStatusValue(
                status: medicine.supplyChainStatus,
                detail: medicine.supplyChainStatusDetail,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
