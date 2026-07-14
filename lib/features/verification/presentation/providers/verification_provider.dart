import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../../../verification/data/models/qr_payload.dart';
import '../../domain/entities/verification_result_entity.dart';
import '../../domain/usecases/verify_by_batch_number.dart';
import '../../domain/usecases/verify_by_qr_code.dart';
import '../../domain/usecases/submit_report_usecase.dart';
import '../../../../core/utils/device_id_service.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/utils/result.dart';
import 'verification_state.dart';

const _kVerifyTimeout = Duration(seconds: 15);
const _kLocationTimeout = Duration(seconds: 4);

class VerificationProvider extends ChangeNotifier {
  final VerifyByQrCodeUseCase _verifyByQrCode;
  final VerifyBySerialUseCase _verifyBySerial;
  final SubmitReportUseCase _submitReport;

  VerificationState _state = const VerificationState();
  VerificationState get state => _state;

  final List<VerificationResultEntity> _scanHistory = [];
  List<VerificationResultEntity> get scanHistory =>
      List.unmodifiable(_scanHistory);

  VerificationProvider({
    required VerifyByQrCodeUseCase verifyByQrCode,
    required VerifyBySerialUseCase verifyBySerial,
    required SubmitReportUseCase submitReport,
  })  : _verifyByQrCode = verifyByQrCode,
        _verifyBySerial = verifyBySerial,
        _submitReport = submitReport;

  Future<void> verifyQrCode(String rawQrString) async {
    log('[Verify] QR scan started — raw: $rawQrString');
    _setState(VerificationState(
      loadState: VerificationLoadState.loading,
      rawQrString: rawQrString,
    ));

    QrPayload payload;
    try {
      final decoded = jsonDecode(rawQrString);
      log('[Verify] JSON type: ${decoded.runtimeType}');

      if (decoded is! Map<String, dynamic>) {
        log('[Verify] Expected Map, got ${decoded.runtimeType}');
        throw const FormatException('QR value is not a JSON object');
      }

      log('[Verify] JSON keys: ${decoded.keys.toList()}');
      log('[Verify]   v   = ${decoded['v']} (${decoded['v']?.runtimeType})');
      log('[Verify]   uid = ${decoded['uid']} (${decoded['uid']?.runtimeType})');
      log('[Verify]   bid = ${decoded['bid']} (${decoded['bid']?.runtimeType})');
      log('[Verify]   h   = ${decoded['h']} (${decoded['h']?.runtimeType})');

      payload = QrPayload.fromRawString(rawQrString);
      log('[Verify] QR parsed OK — uid: ${payload.unitSerial}, bid: ${payload.batchId}');
    } on FormatException catch (e) {
      log('[Verify] QR parse failed: $e');
      _setState(_state.copyWith(
        loadState: VerificationLoadState.failure,
        errorMessage: 'Invalid QR code — not a PharmaChain code.',
      ));
      return;
    } catch (e) {
      log('[Verify] QR parse unexpected error: ${e.runtimeType}: $e');
      _setState(_state.copyWith(
        loadState: VerificationLoadState.failure,
        errorMessage: 'Invalid QR code — not a PharmaChain code.',
      ));
      return;
    }

    try {
      log('[Verify] Getting location...');
      final position = await _getLocation();
      log('[Verify] Location: ${position != null ? '${position.latitude}, ${position.longitude}' : 'unavailable'}');

      log('[Verify] Calling API for unit: ${payload.unitSerial}');
      final result = await _verifyByQrCode(
        unitSerial: payload.unitSerial,
        qrHash: payload.hmacHash,
        latitude: position?.latitude,
        longitude: position?.longitude,
      ).timeout(_kVerifyTimeout);
      _handleResult(result);
    } on TimeoutException {
      log('[Verify] Timed out after ${_kVerifyTimeout.inSeconds}s');
      _setState(_state.copyWith(
        loadState: VerificationLoadState.failure,
        errorMessage: const TimeoutFailure().message,
      ));
    }
  }

  Future<void> verifyBySerial(String unitSerial) async {
    log('[Verify] Manual serial lookup: $unitSerial');
    _setState(const VerificationState(loadState: VerificationLoadState.loading));
    try {
      final result = await _verifyBySerial(unitSerial).timeout(_kVerifyTimeout);
      _handleResult(result);
    } on TimeoutException {
      log('[Verify] Manual lookup timed out after ${_kVerifyTimeout.inSeconds}s');
      _setState(_state.copyWith(
        loadState: VerificationLoadState.failure,
        errorMessage: const TimeoutFailure().message,
      ));
    }
  }

  Future<bool> submitCounterfeitReport() async {
    final rawQrString = _state.rawQrString;
    if (rawQrString == null) {
      log('[Report] No raw QR string in state — aborting');
      return false;
    }

    log('[Report] Getting location...');
    final position = await _getLocation();

    String deviceId;
    try {
      deviceId = await DeviceIdService.getAnonymousDeviceId();
      log('[Report] Device ID obtained (hashed)');
    } catch (e) {
      log('[Report] Device ID failed — $e');
      deviceId = 'unknown';
    }

    log('[Report] Submitting counterfeit report...');
    final result = await _submitReport(
      scannedPayload: rawQrString,
      deviceId: deviceId,
      latitude: position?.latitude,
      longitude: position?.longitude,
    );

    log('[Report] Result: ${result.isSuccess ? 'success' : 'failure'}');
    return result.isSuccess;
  }

  void reset() {
    log('[Verify] State reset');
    _setState(_state.reset());
  }

  void _handleResult(Result<VerificationResultEntity> result) {
    switch (result) {
      case Ok(:final value):
        log('[Verify] API success — status: ${value.status.name}, isDuplicate: ${value.isDuplicateScan}');
        _scanHistory.insert(0, value);
        _setState(_state.copyWith(
          loadState: VerificationLoadState.success,
          result: value,
        ));
      case Err(:final failure):
        log('[Verify] API failure — ${failure.runtimeType}: ${failure.message}');
        _setState(_state.copyWith(
          loadState: VerificationLoadState.failure,
          errorMessage: failure.message,
        ));
    }
  }

  Future<Position?> _getLocation() async {
    try {
      final permission = await Geolocator.checkPermission();
      log('[Verify] Location permission: ${permission.name}');
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
      ).timeout(_kLocationTimeout);
    } catch (e) {
      log('[Verify] Location skipped — $e');
      return null;
    }
  }

  void _setState(VerificationState newState) {
    _state = newState;
    notifyListeners();
  }
}
