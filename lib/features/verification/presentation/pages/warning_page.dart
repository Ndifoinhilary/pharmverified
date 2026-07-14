import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/app_bottom_nav_bar.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../domain/entities/verification_result_entity.dart';
import '../providers/verification_provider.dart';
import '../widgets/immediate_steps_card.dart';

class WarningPage extends StatelessWidget {
  final VerificationResultEntity result;

  const WarningPage({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final isRecalled = result.status == VerificationStatus.recalled;
    final isExpired = result.status == VerificationStatus.expired;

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
            _WarningHeader(result: result),
            Padding(
              padding: const EdgeInsets.all(AppDimensions.spaceMD),
              child: Column(
                children: [
                  _VerificationDetailsCard(result: result),
                  const SizedBox(height: AppDimensions.spaceMD),
                  if (isRecalled && result.medicine != null)
                    _RecallDetailsCard(result: result),
                  if (!isRecalled && !isExpired)
                    const ImmediateStepsCard(),
                  const SizedBox(height: AppDimensions.spaceLG),
                  AppPrimaryButton(
                    label: AppStrings.reportThisProduct,
                    icon: Icons.flag_rounded,
                    onPressed: () => _submitReport(context),
                    backgroundColor: AppColors.error,
                  ),
                  const SizedBox(height: AppDimensions.spaceSM),
                  _ScanAnotherButton(
                    onPressed: () {
                      context.read<VerificationProvider>().reset();
                      context.go(AppRoutes.scan);
                    },
                  ),
                  const SizedBox(height: AppDimensions.spaceMD),
                  _LocationCard(),
                  const SizedBox(height: AppDimensions.spaceMD),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(
        currentTab: BottomNavTab.alerts,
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

class _WarningHeader extends StatelessWidget {
  final VerificationResultEntity result;

  const _WarningHeader({required this.result});

  @override
  Widget build(BuildContext context) {
    final Color headerColor;
    final IconData headerIcon;
    final String title;
    final String description;

    switch (result.status) {
      case VerificationStatus.recalled:
        headerColor = AppColors.error;
        headerIcon = Icons.block_rounded;
        title = AppStrings.recalledTitle;
        description = AppStrings.recalledDescription;
      case VerificationStatus.expired:
        headerColor = AppColors.neutral;
        headerIcon = Icons.timer_off_rounded;
        title = AppStrings.expiredTitle;
        description = AppStrings.expiredDescription;
      default:
        headerColor = AppColors.warningHeader;
        headerIcon = Icons.warning_amber_rounded;
        title = AppStrings.warningTitle;
        description = AppStrings.warningDescription;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: AppDimensions.spaceXL,
        horizontal: AppDimensions.horizontalPadding,
      ),
      color: headerColor,
      child: Column(
        children: [
          Container(
            width: AppDimensions.logoSizeSM,
            height: AppDimensions.logoSizeSM,
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              headerIcon,
              color: AppColors.white,
              size: AppDimensions.iconXL,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceMD),
          Text(
            title,
            style: AppTextStyles.warningTitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimensions.spaceSM),
          Text(
            description,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.white.withValues(alpha: 0.85),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _VerificationDetailsCard extends StatelessWidget {
  final VerificationResultEntity result;

  const _VerificationDetailsCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final t = result.timestamp;
    final formattedTime =
        '${_monthName(t.month)} ${t.day.toString().padLeft(2, '0')}, ${t.year} • '
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:${t.second.toString().padLeft(2, '0')}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceMD),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.verificationDetails,
              style: AppTextStyles.headlineSmall,
            ),
            const SizedBox(height: AppDimensions.spaceSM),
            const Divider(),
            _DetailRow(
              label: AppStrings.scannedBatch,
              value: result.scannedBatch,
              valueColor: AppColors.error,
            ),
            _DetailRow(
              label: AppStrings.timestamp,
              value: formattedTime,
            ),
            if (result.geoLocation != null)
              _DetailRow(
                label: AppStrings.geoLocation,
                value: result.geoLocation!,
              ),
            if (result.medicine != null)
              _DetailRow(
                label: AppStrings.medicineName,
                value: result.medicine!.medicineName,
              ),
            _DetailRow(
              label: AppStrings.registryStatus,
              valueWidget: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Icon(
                    Icons.cancel_outlined,
                    size: 14,
                    color: AppColors.error,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    result.registryStatus ?? AppStrings.entryNotFound,
                    style: AppTextStyles.titleMedium.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ],
              ),
              value: '',
              showDivider: false,
            ),
          ],
        ),
      ),
    );
  }
}

class _RecallDetailsCard extends StatelessWidget {
  final VerificationResultEntity result;

  const _RecallDetailsCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final recallTypeLabel = result.recallType == 'voluntary'
        ? AppStrings.recallTypeVoluntary
        : result.recallType == 'mandatory'
            ? AppStrings.recallTypeMandatory
            : result.recallType ?? '';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceMD),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recall Information',
              style: AppTextStyles.headlineSmall,
            ),
            const SizedBox(height: AppDimensions.spaceSM),
            const Divider(),
            if (result.recallReason != null)
              _DetailRow(
                label: AppStrings.recallReason,
                value: result.recallReason!,
              ),
            if (result.recallType != null)
              _DetailRow(
                label: AppStrings.recallType,
                value: recallTypeLabel,
                showDivider: false,
              ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool showDivider;
  final Widget? valueWidget;

  const _DetailRow({
    required this.label,
    required this.value,
    this.valueColor,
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
                      style: AppTextStyles.titleMedium.copyWith(
                        color: valueColor,
                      ),
                      textAlign: TextAlign.end,
                    ),
              ),
            ],
          ),
        ),
        if (showDivider)
          const Divider(height: 1, color: AppColors.divider),
      ],
    );
  }
}

class _ScanAnotherButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _ScanAnotherButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: AppDimensions.buttonHeight,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.qr_code_scanner_rounded, size: 20),
            const SizedBox(width: AppDimensions.spaceSM),
            Text(AppStrings.scanAnother,
                style: AppTextStyles.labelLarge.copyWith(
                  color: AppColors.textPrimary,
                )),
          ],
        ),
      ),
    );
  }
}

String _monthName(int month) {
  const names = [
    '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return names[month];
}

class _LocationCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 160,
      decoration: BoxDecoration(
        color: AppColors.neutral.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
      ),
      child: Stack(
        children: [
          Center(
            child: Icon(
              Icons.map_outlined,
              size: 64,
              color: AppColors.neutral.withValues(alpha: 0.3),
            ),
          ),
          Positioned(
            bottom: AppDimensions.spaceMD,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spaceMD,
                  vertical: AppDimensions.spaceXS,
                ),
                decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius:
                      BorderRadius.circular(AppDimensions.radiusCircle),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.location_on_rounded,
                        color: AppColors.white, size: 16),
                    const SizedBox(width: AppDimensions.spaceXS),
                    Text(
                      AppStrings.detectedNearLocation,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
