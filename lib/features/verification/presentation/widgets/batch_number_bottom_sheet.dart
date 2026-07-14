import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../../domain/entities/verification_result_entity.dart';
import '../providers/verification_provider.dart';
import '../providers/verification_state.dart';
import 'package:go_router/go_router.dart';

class BatchNumberBottomSheet extends StatefulWidget {
  const BatchNumberBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const BatchNumberBottomSheet(),
    );
  }

  @override
  State<BatchNumberBottomSheet> createState() =>
      _BatchNumberBottomSheetState();
}

// Expected format: anything followed by -UNIT##### (5 digits)
final _serialRe = RegExp(r'^.+-UNIT\d{5}$', caseSensitive: false);

class _BatchNumberBottomSheetState extends State<BatchNumberBottomSheet> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String? _inlineError;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onVerify() async {
    setState(() => _inlineError = null);
    if (!_formKey.currentState!.validate()) return;
    final serial = _controller.text.trim().toUpperCase();

    final provider = context.read<VerificationProvider>();
    await provider.verifyBySerial(serial);

    if (!mounted) return;

    final state = provider.state;

    if (state.hasError) {
      // Network / server / rate-limit — show inline so user stays in sheet
      setState(() => _inlineError = state.errorMessage ?? AppStrings.unknownError);
      return;
    }

    if (state.hasResult) {
      final result = state.result!;

      // Unit not in registry — show inline error, keep sheet open for retry
      if (result.status == VerificationStatus.notFound) {
        setState(() => _inlineError =
            'No drug unit found with that serial number. '
            'Please check the code printed on the packaging and try again.');
        return;
      }

      // Valid result — close sheet and navigate
      Navigator.of(context).pop();
      if (result.isGenuine) {
        context.push(AppRoutes.result, extra: result);
      } else {
        context.push(AppRoutes.warning, extra: result);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      margin: const EdgeInsets.all(AppDimensions.spaceMD),
      padding: EdgeInsets.only(
        left: AppDimensions.spaceLG,
        right: AppDimensions.spaceLG,
        top: AppDimensions.spaceLG,
        bottom: AppDimensions.spaceLG + bottomInset,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.all(
          Radius.circular(AppDimensions.radiusXL),
        ),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.spaceLG),
            Text(
              AppStrings.enterBatchNumber,
              style: AppTextStyles.headlineSmall,
            ),
            const SizedBox(height: AppDimensions.spaceSM),
            Text(
              'Enter the unit serial number printed below the QR code on the medicine packaging.',
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: AppDimensions.spaceLG),
            TextFormField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              onChanged: (_) => setState(() => _inlineError = null),
              decoration: const InputDecoration(
                hintText: AppStrings.batchNumberHint,
                prefixIcon: Icon(Icons.numbers_rounded),
              ),
              validator: (value) {
                final v = value?.trim() ?? '';
                if (v.isEmpty) return 'Please enter a unit serial number';
                if (!_serialRe.hasMatch(v)) {
                  return 'Format must be BATCHID-UNIT##### (e.g. GSK-2024-001-UNIT00001)';
                }
                return null;
              },
            ),
            if (_inlineError != null) ...[
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.error_outline, size: 16, color: Colors.red),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _inlineError!,
                      style: const TextStyle(color: Colors.red, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppDimensions.spaceLG),
            Consumer<VerificationProvider>(
              builder: (_, provider, __) {
                final isLoading =
                    provider.state.loadState == VerificationLoadState.loading;
                return SizedBox(
                  width: double.infinity,
                  height: AppDimensions.buttonHeight,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _onVerify,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppDimensions.radiusMD),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: AppColors.white,
                            ),
                          )
                        : Text(AppStrings.verify,
                            style: AppTextStyles.labelLarge),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
