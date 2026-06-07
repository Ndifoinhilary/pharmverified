import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../models/verification_result_model.dart';

abstract interface class VerificationRemoteDataSource {
  Future<VerificationResultModel> verifyByQrCode(String qrData);
  Future<VerificationResultModel> verifyByBatchNumber(String batchNumber);
}

class VerificationRemoteDataSourceImpl
    implements VerificationRemoteDataSource {
  final Dio _dio;

  const VerificationRemoteDataSourceImpl(this._dio);

  @override
  Future<VerificationResultModel> verifyByQrCode(String qrData) async {
    final response = await _dio.post(
      ApiEndpoints.verifyQrCode,
      data: {'qr_data': qrData},
    );
    return VerificationResultModel.fromJson(
        response.data as Map<String, dynamic>);
  }

  @override
  Future<VerificationResultModel> verifyByBatchNumber(
      String batchNumber) async {
    final response = await _dio.get(
      ApiEndpoints.verifyBatchNumber(batchNumber),
    );
    return VerificationResultModel.fromJson(
        response.data as Map<String, dynamic>);
  }
}
