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

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Medicine not found in registry.']);
}

class ScanFailure extends Failure {
  const ScanFailure([super.message = 'Failed to scan QR code.']);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'An unknown error occurred.']);
}
