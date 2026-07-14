abstract class Failure {
  final String message;
  const Failure(this.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Network error. Please check your connection.']);
}

class ServerFailure extends Failure {
  final int? statusCode;
  const ServerFailure({
    String message = 'Server error. Please try again.',
    this.statusCode,
  }) : super(message);
}

class RateLimitFailure extends Failure {
  const RateLimitFailure([super.message = 'Too many scans. Please wait a moment and try again.']);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Medicine not found in registry.']);
}

class ScanFailure extends Failure {
  const ScanFailure([super.message = 'Failed to scan QR code.']);
}

class TimeoutFailure extends Failure {
  const TimeoutFailure([super.message = 'Verification is taking too long. Please try again.']);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'An unknown error occurred.']);
}

class ApiException implements Exception {
  final String code;
  final String message;

  const ApiException({required this.code, required this.message});

  factory ApiException.fromBody(Map<String, dynamic> body) {
    final error = body['error'] as Map<String, dynamic>? ?? {};
    return ApiException(
      code: error['code'] as String? ?? 'UNKNOWN_ERROR',
      message: error['message'] as String? ?? 'An unknown error occurred',
    );
  }

  @override
  String toString() => 'ApiException($code): $message';
}
