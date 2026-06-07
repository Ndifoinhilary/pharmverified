abstract final class ApiEndpoints {
  static const String baseUrl = 'https://api.pharmverified.com/v1';

  static const String verifyQrCode = '/verify/qr';
  static String verifyBatchNumber(String batch) => '/verify/batch/$batch';
  static const String reportProduct = '/report';
  static const String scanHistory = '/history';
}
