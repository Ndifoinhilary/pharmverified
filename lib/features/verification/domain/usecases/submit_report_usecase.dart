import '../../../../core/utils/result.dart';
import '../repositories/verification_repository.dart';

class SubmitReportUseCase {
  final VerificationRepository _repository;

  const SubmitReportUseCase(this._repository);

  Future<Result<String>> call({
    required String scannedPayload,
    required String deviceId,
    double? latitude,
    double? longitude,
  }) =>
      _repository.submitReport(
        scannedPayload: scannedPayload,
        deviceId: deviceId,
        latitude: latitude,
        longitude: longitude,
      );
}
