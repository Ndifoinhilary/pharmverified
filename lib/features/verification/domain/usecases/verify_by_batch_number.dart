import '../../../../core/utils/result.dart';
import '../entities/verification_result_entity.dart';
import '../repositories/verification_repository.dart';

class VerifyByBatchNumberUseCase {
  final VerificationRepository _repository;

  const VerifyByBatchNumberUseCase(this._repository);

  Future<Result<VerificationResultEntity>> call(String batchNumber) =>
      _repository.verifyByBatchNumber(batchNumber);
}
