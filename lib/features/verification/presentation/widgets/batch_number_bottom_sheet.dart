import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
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

class _BatchNumberBottomSheetState extends State<BatchNumberBottomSheet> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onVerify() async {
    if (!_formKey.currentState!.validate()) return;
    final batchNumber = _controller.text.trim();

    final provider = context.read<VerificationProvider>();
    await provider.verifyBatchNumber(batchNumber);

    if (!mounted) return;
    Navigator.of(context).pop();

    final state = provider.state;
    if (state.hasResult) {
      final result = state.result!;
      if (result.isGenuine) {
        context.push(AppRoutes.result, extra: result);
      } else {
        context.push(AppRoutes.warning, extra: result);
      }
    } else if (state.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.errorMessage ?? AppStrings.unknownError)),
      );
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
              'Enter the batch number printed on the medicine packaging.',
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: AppDimensions.spaceLG),
            TextFormField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                hintText: AppStrings.batchNumberHint,
                prefixIcon: Icon(Icons.numbers_rounded),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a batch number';
                }
                return null;
              },
            ),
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
