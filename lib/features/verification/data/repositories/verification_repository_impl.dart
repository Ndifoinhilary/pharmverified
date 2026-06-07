import 'package:dio/dio.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/verification_result_entity.dart';
import '../../domain/repositories/verification_repository.dart';
import '../datasources/verification_remote_datasource.dart';

class VerificationRepositoryImpl implements VerificationRepository {
  final VerificationRemoteDataSource _dataSource;

  const VerificationRepositoryImpl(this._dataSource);

  @override
  Future<Result<VerificationResultEntity>> verifyByQrCode(
      String qrData) async {
    try {
      final result = await _dataSource.verifyByQrCode(qrData);
      return Ok(result);
    } on DioException catch (e) {
      return Err(_mapDioException(e));
    } catch (_) {
      return const Err(UnknownFailure());
    }
  }

  @override
  Future<Result<VerificationResultEntity>> verifyByBatchNumber(
      String batchNumber) async {
    try {
      final result = await _dataSource.verifyByBatchNumber(batchNumber);
      return Ok(result);
    } on DioException catch (e) {
      return Err(_mapDioException(e));
    } catch (_) {
      return const Err(UnknownFailure());
    }
  }

  Failure _mapDioException(DioException e) {
    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.connectionError =>
        const NetworkFailure(),
      DioExceptionType.badResponse => ServerFailure(
          statusCode: e.response?.statusCode,
          message: e.response?.data?['message'] as String? ??
              'Server error.',
        ),
      _ => const UnknownFailure(),
    };
  }
}
