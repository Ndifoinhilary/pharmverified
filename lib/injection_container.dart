import 'package:dio/dio.dart';

import 'core/network/api_client.dart';
import 'features/verification/data/datasources/verification_remote_datasource.dart';
import 'features/verification/data/repositories/verification_repository_impl.dart';
import 'features/verification/domain/repositories/verification_repository.dart';
import 'features/verification/domain/usecases/verify_by_batch_number.dart';
import 'features/verification/domain/usecases/verify_by_qr_code.dart';
import 'features/verification/presentation/providers/verification_provider.dart';

class InjectionContainer {
  InjectionContainer._();

  static late final Dio _dio;
  static late final VerificationRemoteDataSource _remoteDataSource;
  static late final VerificationRepository _repository;
  static late final VerifyByQrCodeUseCase _verifyByQrCode;
  static late final VerifyByBatchNumberUseCase _verifyByBatchNumber;

  static void init() {
    _dio = ApiClient.create();
    _remoteDataSource = VerificationRemoteDataSourceImpl(_dio);
    _repository = VerificationRepositoryImpl(_remoteDataSource);
    _verifyByQrCode = VerifyByQrCodeUseCase(_repository);
    _verifyByBatchNumber = VerifyByBatchNumberUseCase(_repository);
  }

  static VerificationProvider get verificationProvider => VerificationProvider(
        verifyByQrCode: _verifyByQrCode,
        verifyByBatchNumber: _verifyByBatchNumber,
      );
}
