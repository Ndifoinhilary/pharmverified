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
  Future<Result<VerificationResultEntity>> verifyByQrCode({
    required String unitSerial,
    required String qrHash,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final result = await _dataSource.verifyUnit(
        unitSerial: unitSerial,
        qrHash: qrHash,
        latitude: latitude,
        longitude: longitude,
      );
      return Ok(result);
    } on DioException catch (e) {
      return Err(_mapDioException(e));
    } on ApiException catch (e) {
      return Err(ServerFailure(message: e.message));
    } catch (_) {
      return const Err(UnknownFailure());
    }
  }

  @override
  Future<Result<VerificationResultEntity>> verifyBySerial(
      String unitSerial) async {
    try {
      final result = await _dataSource.verifyUnit(unitSerial: unitSerial);
      return Ok(result);
    } on DioException catch (e) {
      return Err(_mapDioException(e));
    } on ApiException catch (e) {
      return Err(ServerFailure(message: e.message));
    } catch (_) {
      return const Err(UnknownFailure());
    }
  }

  @override
  Future<Result<String>> submitReport({
    required String scannedPayload,
    required String deviceId,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final reportId = await _dataSource.submitReport(
        scannedPayload: scannedPayload,
        deviceId: deviceId,
        latitude: latitude,
        longitude: longitude,
      );
      return Ok(reportId);
    } on DioException catch (e) {
      return Err(_mapDioException(e));
    } on ApiException catch (e) {
      return Err(ServerFailure(message: e.message));
    } catch (_) {
      return const Err(UnknownFailure());
    }
  }

  Failure _mapDioException(DioException e) {
    if (e.response?.statusCode == 429) return const RateLimitFailure();
    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.connectionError =>
        const NetworkFailure(),
      DioExceptionType.badResponse => ServerFailure(
          statusCode: e.response?.statusCode,
          message: (e.response?.data as Map<String, dynamic>?)?['error']
                  ?['message'] as String? ??
              'Server error.',
        ),
      _ => const UnknownFailure(),
    };
  }
}
