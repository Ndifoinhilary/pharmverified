abstract final class ApiEndpoints {
  static const String baseUrl = 'http://192.168.1.148:3001/api/v1';

  static String verifyUnit(String unitSerial) =>
      '/verify/${Uri.encodeComponent(unitSerial)}';
  static const String reportProduct = '/verify/report';
}
