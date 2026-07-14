import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/app_logger.dart';
import '../providers/verification_provider.dart';
import '../widgets/batch_number_bottom_sheet.dart';
import '../widgets/qr_scan_overlay.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> with WidgetsBindingObserver {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _requestLocationPermission();
  }

  Future<void> _requestLocationPermission() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }
    } catch (_) {}
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _controller.start();
    } else if (state == AppLifecycleState.paused) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;
    final barcode = capture.barcodes.firstOrNull;
    final qrData = barcode?.rawValue;
    if (qrData == null) return;

    log('[ScanPage] QR detected — starting verification');
    setState(() => _isProcessing = true);
    await _controller.stop();

    if (!mounted) return;

    try {
      final provider = context.read<VerificationProvider>();
      await provider.verifyQrCode(qrData);

      if (!mounted) return;
      final state = provider.state;
      if (state.hasResult) {
        final result = state.result!;
        if (result.isGenuine) {
          context.pushReplacement(AppRoutes.result, extra: result);
        } else {
          context.pushReplacement(AppRoutes.warning, extra: result);
        }
      } else {
        log('[ScanPage] Verification ended without result — error: ${state.errorMessage}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.errorMessage ?? AppStrings.scanError),
          ),
        );
        setState(() => _isProcessing = false);
        _controller.start();
      }
    } catch (e, stack) {
      log('[ScanPage] Unexpected error: $e\n$stack');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.scanError)),
      );
      setState(() => _isProcessing = false);
      _controller.start();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scanBackground,
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),
          const QrScanOverlay(),
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(context),
                const Spacer(),
                _buildBottomBar(context),
              ],
            ),
          ),
          if (_isProcessing) _buildLoadingOverlay(),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spaceMD,
        vertical: AppDimensions.spaceSM,
      ),
      child: Row(
        children: [
          _CircleIconButton(
            icon: Icons.arrow_back_rounded,
            onTap: () => context.pop(),
          ),
          const Spacer(),
          Text(
            AppStrings.scanTitle,
            style: AppTextStyles.titleLarge.copyWith(
              color: AppColors.white,
            ),
          ),
          const Spacer(),
          _CircleIconButton(
            icon: Icons.location_on_outlined,
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceLG),
      child: Column(
        children: [
          Text(
            AppStrings.scanInstruction,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.white.withValues(alpha: 0.9),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimensions.spaceXS),
          Text(
            AppStrings.keepCodeInFrame,
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.secondary,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceLG),
          Row(
            children: [
              Expanded(
                child: _ScanActionButton(
                  icon: Icons.upload_rounded,
                  label: AppStrings.upload,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Upload coming soon')),
                    );
                  },
                ),
              ),
              const SizedBox(width: AppDimensions.spaceMD),
              Expanded(
                child: _ScanActionButton(
                  icon: Icons.keyboard_rounded,
                  label: AppStrings.enterCode,
                  onTap: () async {
                    await _controller.stop();
                    if (!context.mounted) return;
                    await BatchNumberBottomSheet.show(context);
                    _controller.start();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceMD),
        ],
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: AppColors.scanBackground.withValues(alpha: 0.7),
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppColors.secondary),
            SizedBox(height: AppDimensions.spaceMD),
            Text(
              AppStrings.verifying,
              style: TextStyle(color: AppColors.white, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.15),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.white, size: 20),
      ),
    );
  }
}

class _ScanActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ScanActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.white, size: 20),
            const SizedBox(width: AppDimensions.spaceXS),
            Text(
              label,
              style: AppTextStyles.labelMedium.copyWith(
                color: AppColors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
