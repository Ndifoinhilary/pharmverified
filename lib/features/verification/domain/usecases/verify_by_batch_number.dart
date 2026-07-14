import '../../../../core/utils/result.dart';
import '../entities/verification_result_entity.dart';
import '../repositories/verification_repository.dart';

class VerifyBySerialUseCase {
  final VerificationRepository _repository;

  const VerifyBySerialUseCase(this._repository);

  Future<Result<VerificationResultEntity>> call(String unitSerial) =>
      _repository.verifyBySerial(unitSerial);
}
