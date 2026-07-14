import 'package:dio/dio.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/verification_result_model.dart';

abstract interface class VerificationRemoteDataSource {
  Future<VerificationResultModel> verifyUnit({
    required String unitSerial,
    String? qrHash,
    double? latitude,
    double? longitude,
  });

  Future<String> submitReport({
    required String scannedPayload,
    required String deviceId,
    double? latitude,
    double? longitude,
  });
}

class VerificationRemoteDataSourceImpl
    implements VerificationRemoteDataSource {
  final Dio _dio;

  const VerificationRemoteDataSourceImpl(this._dio);

  @override
  Future<VerificationResultModel> verifyUnit({
    required String unitSerial,
    String? qrHash,
    double? latitude,
    double? longitude,
  }) async {
    final params = <String, String>{};
    if (qrHash != null) params['qrHash'] = qrHash;
    if (latitude != null) params['lat'] = latitude.toString();
    if (longitude != null) params['lng'] = longitude.toString();

    final url = '${ApiEndpoints.baseUrl}${ApiEndpoints.verifyUnit(unitSerial)}';
    log('[API] GET $url — params: $params');

    final response = await _dio.get(
      ApiEndpoints.verifyUnit(unitSerial),
      queryParameters: params.isNotEmpty ? params : null,
    );

    log('[API] Response ${response.statusCode}: ${response.data}');

    final body = response.data as Map<String, dynamic>;
    if (body['success'] != true) {
      log('[API] success=false — error: ${body['error']}');
      throw ApiException.fromBody(body);
    }

    final data = body['data'] as Map<String, dynamic>;
    log('[API] Parsed status: ${data['status']}');

    return VerificationResultModel.fromJson(
      data,
      scannedValue: unitSerial,
      timestamp: DateTime.now(),
      geoLocation: latitude != null && longitude != null
          ? '$latitude, $longitude'
          : null,
    );
  }

  @override
  Future<String> submitReport({
    required String scannedPayload,
    required String deviceId,
    double? latitude,
    double? longitude,
  }) async {
    final payload = <String, dynamic>{
      'scannedPayload': scannedPayload,
      'deviceId': deviceId,
    };
    if (latitude != null) payload['geoLat'] = latitude;
    if (longitude != null) payload['geoLng'] = longitude;

    log('[API] POST ${ApiEndpoints.baseUrl}${ApiEndpoints.reportProduct}');

    final response = await _dio.post(
      ApiEndpoints.reportProduct,
      data: payload,
    );

    log('[API] Report response ${response.statusCode}: ${response.data}');

    final body = response.data as Map<String, dynamic>;
    if (body['success'] != true) {
      log('[API] Report success=false — error: ${body['error']}');
      throw ApiException.fromBody(body);
    }

    final reportId = (body['data'] as Map<String, dynamic>)['reportId'] as String;
    log('[API] Report submitted — reportId: $reportId');
    return reportId;
  }
}
