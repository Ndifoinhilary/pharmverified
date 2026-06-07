import 'package:flutter/foundation.dart';

import '../../domain/entities/verification_result_entity.dart';
import '../../domain/usecases/verify_by_batch_number.dart';
import '../../domain/usecases/verify_by_qr_code.dart';
import '../../../../core/utils/result.dart';
import 'verification_state.dart';

class VerificationProvider extends ChangeNotifier {
  final VerifyByQrCodeUseCase _verifyByQrCode;
  final VerifyByBatchNumberUseCase _verifyByBatchNumber;

  VerificationState _state = const VerificationState();
  VerificationState get state => _state;

  final List<VerificationResultEntity> _scanHistory = [];
  List<VerificationResultEntity> get scanHistory =>
      List.unmodifiable(_scanHistory);

  VerificationProvider({
    required VerifyByQrCodeUseCase verifyByQrCode,
    required VerifyByBatchNumberUseCase verifyByBatchNumber,
  })  : _verifyByQrCode = verifyByQrCode,
        _verifyByBatchNumber = verifyByBatchNumber;

  Future<void> verifyQrCode(String qrData) async {
    _setState(_state.copyWith(loadState: VerificationLoadState.loading));

    final result = await _verifyByQrCode(qrData);
    _handleResult(result);
  }

  Future<void> verifyBatchNumber(String batchNumber) async {
    _setState(_state.copyWith(loadState: VerificationLoadState.loading));

    final result = await _verifyByBatchNumber(batchNumber);
    _handleResult(result);
  }

  void reset() {
    _setState(_state.reset());
  }

  void _handleResult(Result<VerificationResultEntity> result) {
    switch (result) {
      case Ok(:final value):
        _scanHistory.insert(0, value);
        _setState(_state.copyWith(
          loadState: VerificationLoadState.success,
          result: value,
        ));
      case Err(:final failure):
        _setState(_state.copyWith(
          loadState: VerificationLoadState.failure,
          errorMessage: failure.message,
        ));
    }
  }

  void _setState(VerificationState newState) {
    _state = newState;
    notifyListeners();
  }
}
