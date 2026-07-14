import 'dart:convert';

class QrPayload {
  final int version;
  final String unitSerial;
  final String batchId;
  final String hmacHash;

  QrPayload({
    required this.version,
    required this.unitSerial,
    required this.batchId,
    required this.hmacHash,
  });

  factory QrPayload.fromRawString(String raw) {
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return QrPayload(
        // Use num → toInt() so both JSON int and double survive the cast.
        version: (json['v'] as num).toInt(),
        unitSerial: json['uid'] as String,
        batchId: json['bid'] as String,
        hmacHash: json['h'] as String,
      );
    } catch (_) {
      throw const FormatException('Not a valid PharmaChain QR code');
    }
  }
}
