import 'package:dio/dio.dart';

import 'core/network/api_client.dart';
import 'features/verification/data/datasources/verification_remote_datasource.dart';
import 'features/verification/data/repositories/verification_repository_impl.dart';
import 'features/verification/domain/repositories/verification_repository.dart';
import 'features/verification/domain/usecases/verify_by_batch_number.dart';
import 'features/verification/domain/usecases/verify_by_qr_code.dart';
import 'features/verification/domain/usecases/submit_report_usecase.dart';
import 'features/verification/presentation/providers/verification_provider.dart';

class InjectionContainer {
  InjectionContainer._();

  static late final Dio _dio;
  static late final VerificationRemoteDataSource _remoteDataSource;
  static late final VerificationRepository _repository;
  static late final VerifyByQrCodeUseCase _verifyByQrCode;
  static late final VerifyBySerialUseCase _verifyBySerial;
  static late final SubmitReportUseCase _submitReport;

  static void init() {
    _dio = ApiClient.create();
    _remoteDataSource = VerificationRemoteDataSourceImpl(_dio);
    _repository = VerificationRepositoryImpl(_remoteDataSource);
    _verifyByQrCode = VerifyByQrCodeUseCase(_repository);
    _verifyBySerial = VerifyBySerialUseCase(_repository);
    _submitReport = SubmitReportUseCase(_repository);
  }

  static VerificationProvider get verificationProvider => VerificationProvider(
        verifyByQrCode: _verifyByQrCode,
        verifyBySerial: _verifyBySerial,
        submitReport: _submitReport,
      );
}
