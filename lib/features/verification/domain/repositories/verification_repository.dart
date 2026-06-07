import '../../../../core/utils/result.dart';
import '../entities/verification_result_entity.dart';

abstract interface class VerificationRepository {
  Future<Result<VerificationResultEntity>> verifyByQrCode(String qrData);
  Future<Result<VerificationResultEntity>> verifyByBatchNumber(
      String batchNumber);
}
