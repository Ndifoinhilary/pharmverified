import '../../../../core/utils/result.dart';
import '../entities/verification_result_entity.dart';
import '../repositories/verification_repository.dart';

class VerifyByQrCodeUseCase {
  final VerificationRepository _repository;

  const VerifyByQrCodeUseCase(this._repository);

  Future<Result<VerificationResultEntity>> call({
    required String unitSerial,
    required String qrHash,
    double? latitude,
    double? longitude,
  }) =>
      _repository.verifyByQrCode(
        unitSerial: unitSerial,
        qrHash: qrHash,
        latitude: latitude,
        longitude: longitude,
      );
}
