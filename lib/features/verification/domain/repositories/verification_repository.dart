import '../../../../core/utils/result.dart';
import '../entities/verification_result_entity.dart';

abstract interface class VerificationRepository {
  Future<Result<VerificationResultEntity>> verifyByQrCode({
    required String unitSerial,
    required String qrHash,
    double? latitude,
    double? longitude,
  });

  Future<Result<VerificationResultEntity>> verifyBySerial(String unitSerial);

  Future<Result<String>> submitReport({
    required String scannedPayload,
    required String deviceId,
    double? latitude,
    double? longitude,
  });
}
