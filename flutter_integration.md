# PharmaChain — Flutter Mobile API Integration Guide

**API Version:** 1.1.0  
**Base URL (devnet):** `https://your-api-host.com/api/v1`  
**Authentication:** None required — Flutter app is public-only  
**Protocol:** HTTPS (TLS 1.2+)

---

## Overview

The Flutter app is a **read-only, public, stateless** client. It has exactly two responsibilities:

1. **Scan a unit QR code** and call `GET /verify/:unitSerial` to check authenticity
2. **Submit a counterfeit report** via `POST /verify/report` when a scan returns a suspicious result

The Flutter app does **not** log in, does **not** manage drug batches, and does **not** interact with the Solana blockchain directly. All of that is handled by the authenticated dashboard and backend.

---

## Section 1 — QR Code Format

Every physical drug package has a QR code printed on it. When your Flutter QR scanner decodes it, the raw string is a JSON object:

```json
{
  "v": 1,
  "uid": "GSK-2024-001-UNIT00042",
  "bid": "GSK-2024-001",
  "h": "a3f9c2e8b1d4..."
}
```

| Field | Type | Description |
|-------|------|-------------|
| `v` | `int` | Payload version. Always `1`. |
| `uid` | `String` | Unit serial number. This is the primary lookup key. |
| `bid` | `String` | Parent batch identifier. |
| `h` | `String` | HMAC-SHA256 hex of `uid + bid`. The backend validates this before any database lookup. |

### Parse the QR payload in Dart

```dart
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
    final Map<String, dynamic> json = jsonDecode(raw);
    return QrPayload(
      version: json['v'] as int,
      unitSerial: json['uid'] as String,
      batchId: json['bid'] as String,
      hmacHash: json['h'] as String,
    );
  }
}
```

**Important:** Pass `h` exactly as-is to the backend in the `qrHash` query parameter. Never recompute it in the app — the HMAC secret lives only on the server.

---

## Section 2 — HTTP Client Setup

Add `http` (or `dio`) to your `pubspec.yaml`:

```yaml
dependencies:
  http: ^1.2.0
```

Base client:

```dart
import 'package:http/http.dart' as http;
import 'dart:convert';

const String kApiBase = 'https://your-api-host.com/api/v1';

Future<Map<String, dynamic>> _get(String path) async {
  final uri = Uri.parse('$kApiBase$path');
  final response = await http.get(uri, headers: {'Accept': 'application/json'});

  if (response.statusCode == 200) {
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (body['success'] == true) {
      return body['data'] as Map<String, dynamic>;
    }
    throw ApiException.fromBody(body);
  }
  throw ApiException(
    code: 'HTTP_ERROR',
    message: 'Server returned ${response.statusCode}',
    statusCode: response.statusCode,
  );
}

Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) async {
  final uri = Uri.parse('$kApiBase$path');
  final response = await http.post(
    uri,
    headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
    body: jsonEncode(body),
  );

  final parsed = jsonDecode(response.body) as Map<String, dynamic>;
  if (parsed['success'] == true) {
    return parsed['data'] as Map<String, dynamic>;
  }
  throw ApiException.fromBody(parsed);
}
```

### Standard Response Envelope

Every API response follows this shape:

```json
// Success
{
  "success": true,
  "data": { ... },
  "meta": { "timestamp": "2026-06-08T10:00:00Z", "requestId": "uuid" }
}

// Error
{
  "success": false,
  "error": {
    "code": "UNIT_NOT_FOUND",
    "message": "Unit serial not found in registry",
    "details": {}
  }
}
```

### Error model

```dart
class ApiException implements Exception {
  final String code;
  final String message;
  final int statusCode;

  ApiException({required this.code, required this.message, required this.statusCode});

  factory ApiException.fromBody(Map<String, dynamic> body) {
    final error = body['error'] as Map<String, dynamic>? ?? {};
    return ApiException(
      code: error['code'] as String? ?? 'UNKNOWN_ERROR',
      message: error['message'] as String? ?? 'An unknown error occurred',
      statusCode: 0,
    );
  }

  @override
  String toString() => 'ApiException($code): $message';
}
```

---

## Section 3 — Verify Endpoint (Primary Feature)

### `GET /verify/:unitSerial?qrHash=<hmac_hex>`

**Authentication:** None  
**Rate limit:** 200 requests / 15 minutes per IP

This is the only endpoint the Flutter scanner page calls.

#### Request

```dart
class VerifyService {
  Future<VerifyResult> verifyUnit({
    required String unitSerial,
    required String qrHash,
    double? latitude,
    double? longitude,
  }) async {
    final params = StringBuffer('?qrHash=${Uri.encodeComponent(qrHash)}');
    if (latitude != null)  params.write('&lat=$latitude');
    if (longitude != null) params.write('&lng=$longitude');

    final path = '/verify/${Uri.encodeComponent(unitSerial)}$params';
    final data = await _get(path);
    return VerifyResult.fromJson(data);
  }
}
```

Pass `latitude` and `longitude` when you have location permission. The backend uses them for geographic anomaly detection (duplicate scans from locations 500+ km apart within 60 minutes trigger an alert).

#### Response — Genuine (HTTP 200)

```json
{
  "success": true,
  "data": {
    "status": "genuine",
    "unitSerial": "GSK-2024-001-UNIT00042",
    "batchId": "GSK-2024-001",
    "productName": "Amoxicillin 500mg",
    "brand": "Amoxil",
    "manufacturer": "GSK Pharmaceuticals",
    "manufactureDate": "2024-01-15",
    "expiryDate": "2026-12-31",
    "supplyChainStatus": "delivered",
    "scanCount": 1,
    "txSignature": "5Hz9pX...",
    "explorerUrl": "https://explorer.solana.com/tx/5Hz9pX...?cluster=devnet"
  }
}
```

#### Response — Duplicate scan warning (HTTP 200)

Returned when `scanCount > 1` and the unit has been dispensed. The `status` is still `"genuine"` but the `warning` field is present.

```json
{
  "success": true,
  "data": {
    "status": "genuine",
    "warning": "DUPLICATE_SCAN",
    "warningMessage": "This unit was already dispensed at Central Pharmacy on 25/01/2024. If you did not receive it there, this may be a copied product.",
    "scanCount": 2,
    "dispensedAt": "2024-01-25T14:32:00Z",
    "dispensedAtOrg": "Central Pharmacy"
  }
}
```

#### Response — Recalled (HTTP 200)

```json
{
  "success": true,
  "data": {
    "status": "recalled",
    "unitSerial": "GSK-2024-001-UNIT00042",
    "batchId": "GSK-2024-001",
    "productName": "Amoxicillin 500mg",
    "brand": "Amoxil",
    "manufacturer": "GSK Pharmaceuticals",
    "recallReason": "Contamination detected in batch during QC audit.",
    "recallType": "voluntary",
    "txSignature": "5Hz9pX...",
    "explorerUrl": "https://explorer.solana.com/tx/5Hz9pX...?cluster=devnet"
  }
}
```

#### Response — Expired (HTTP 200)

```json
{
  "success": true,
  "data": {
    "status": "expired",
    "unitSerial": "GSK-2024-001-UNIT00042",
    "batchId": "GSK-2024-001",
    "productName": "Amoxicillin 500mg",
    "brand": "Amoxil",
    "manufacturer": "GSK Pharmaceuticals",
    "expiryDate": "2023-12-31",
    "txSignature": "5Hz9pX...",
    "explorerUrl": "https://explorer.solana.com/tx/5Hz9pX...?cluster=devnet"
  }
}
```

#### Response — Not found / tampered QR (HTTP 200)

```json
{
  "success": true,
  "data": { "status": "not_found" }
}
```

This is returned when:
- The HMAC hash doesn't match (tampered QR payload), or
- The unit serial doesn't exist in the registry

### Result Data Model

```dart
enum ScanStatus { genuine, recalled, expired, notFound }

class VerifyResult {
  final ScanStatus status;

  // Populated for genuine, recalled, expired
  final String? unitSerial;
  final String? batchId;
  final String? productName;
  final String? brand;
  final String? manufacturer;
  final String? manufactureDate;
  final String? expiryDate;
  final String? supplyChainStatus;
  final int? scanCount;
  final String? txSignature;
  final String? explorerUrl;

  // Recalled
  final String? recallReason;
  final String? recallType; // "voluntary" | "mandatory"

  // Duplicate scan warning — status is still "genuine"
  final String? warning;        // "DUPLICATE_SCAN" if set
  final String? warningMessage;
  final String? dispensedAt;
  final String? dispensedAtOrg;

  VerifyResult({
    required this.status,
    this.unitSerial,
    this.batchId,
    this.productName,
    this.brand,
    this.manufacturer,
    this.manufactureDate,
    this.expiryDate,
    this.supplyChainStatus,
    this.scanCount,
    this.txSignature,
    this.explorerUrl,
    this.recallReason,
    this.recallType,
    this.warning,
    this.warningMessage,
    this.dispensedAt,
    this.dispensedAtOrg,
  });

  bool get isDuplicateScan => warning == 'DUPLICATE_SCAN';

  factory VerifyResult.fromJson(Map<String, dynamic> json) {
    final statusStr = json['status'] as String;
    final ScanStatus status;
    switch (statusStr) {
      case 'genuine':
        status = ScanStatus.genuine;
        break;
      case 'recalled':
        status = ScanStatus.recalled;
        break;
      case 'expired':
        status = ScanStatus.expired;
        break;
      default:
        status = ScanStatus.notFound;
    }

    return VerifyResult(
      status: status,
      unitSerial: json['unitSerial'] as String?,
      batchId: json['batchId'] as String?,
      productName: json['productName'] as String?,
      brand: json['brand'] as String?,
      manufacturer: json['manufacturer'] as String?,
      manufactureDate: json['manufactureDate'] as String?,
      expiryDate: json['expiryDate'] as String?,
      supplyChainStatus: json['supplyChainStatus'] as String?,
      scanCount: json['scanCount'] as int?,
      txSignature: json['txSignature'] as String?,
      explorerUrl: json['explorerUrl'] as String?,
      recallReason: json['recallReason'] as String?,
      recallType: json['recallType'] as String?,
      warning: json['warning'] as String?,
      warningMessage: json['warningMessage'] as String?,
      dispensedAt: json['dispensedAt'] as String?,
      dispensedAtOrg: json['dispensedAtOrg'] as String?,
    );
  }
}
```

### Scan flow (complete)

```dart
Future<void> handleQrScan(String rawQrString) async {
  try {
    // 1. Parse QR payload
    final payload = QrPayload.fromRawString(rawQrString);

    // 2. Get location (optional — grant permission first)
    Position? position;
    try {
      position = await Geolocator.getCurrentPosition();
    } catch (_) {}

    // 3. Call verify endpoint
    final result = await VerifyService().verifyUnit(
      unitSerial: payload.unitSerial,
      qrHash: payload.hmacHash,
      latitude: position?.latitude,
      longitude: position?.longitude,
    );

    // 4. Show appropriate UI
    switch (result.status) {
      case ScanStatus.genuine:
        if (result.isDuplicateScan) {
          showDuplicateScanWarning(result);
        } else {
          showGenuineResult(result);
        }
        break;
      case ScanStatus.recalled:
        showRecalledWarning(result);
        break;
      case ScanStatus.expired:
        showExpiredWarning(result);
        break;
      case ScanStatus.notFound:
        showNotFoundScreen();
        promptUserToReport(rawQrString);
        break;
    }
  } on FormatException {
    showError('Invalid QR code — not a PharmaChain code.');
  } on ApiException catch (e) {
    showError(e.message);
  }
}
```

---

## Section 4 — Counterfeit Report Endpoint

### `POST /verify/report`

**Authentication:** None  
**Use case:** Called when `status = not_found` or the user suspects a fake product.

#### Request body

```json
{
  "scannedPayload": "<raw QR string as scanned>",
  "deviceId": "<HMAC-SHA256 of device fingerprint — never raw device ID>",
  "geoLat": 40.7128,
  "geoLng": -74.0060
}
```

| Field | Type | Required | Notes |
|-------|------|----------|-------|
| `scannedPayload` | `String` | Yes | The raw string from the QR scanner, unmodified |
| `deviceId` | `String` | Yes | HMAC hash of device ID — never send the raw device identifier |
| `geoLat` | `double` | No | Latitude of scan location |
| `geoLng` | `double` | No | Longitude of scan location |

#### Generating a privacy-safe device ID in Dart

```dart
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:device_info_plus/device_info_plus.dart';

Future<String> getAnonymousDeviceId() async {
  final deviceInfo = DeviceInfoPlugin();
  String rawId;
  if (Platform.isAndroid) {
    final info = await deviceInfo.androidInfo;
    rawId = info.id;
  } else {
    final info = await deviceInfo.iosInfo;
    rawId = info.identifierForVendor ?? 'unknown';
  }

  // HMAC with a fixed salt — prevents reverse-lookup of raw device ID
  const salt = 'pharmachain-device-v1';
  final key = utf8.encode(salt);
  final bytes = utf8.encode(rawId);
  final hmac = Hmac(sha256, key);
  return hmac.convert(bytes).toString();
}
```

#### Request (Dart)

```dart
class ReportService {
  Future<String> submitCounterfeitReport({
    required String scannedPayload,
    required String deviceId,
    double? latitude,
    double? longitude,
  }) async {
    final data = await _post('/verify/report', {
      'scannedPayload': scannedPayload,
      'deviceId': deviceId,
      if (latitude != null) 'geoLat': latitude,
      if (longitude != null) 'geoLng': longitude,
    });
    return data['reportId'] as String;
  }
}
```

#### Response (HTTP 201)

```json
{
  "success": true,
  "data": { "reportId": "c4e3a7f0-1234-5678-abcd-ef0123456789" }
}
```

---

## Section 5 — UI Display Mapping

### Status → colour and copy

| `status` | Background | Icon | Headline | Action |
|---------|-----------|------|----------|--------|
| `genuine` | Green `#1D9E75` | ✓ shield | **Genuine Product** | Show drug details |
| `genuine` + `warning: DUPLICATE_SCAN` | Amber `#F5A623` | ⚠ | **Possible Copied QR** | Show warning message |
| `recalled` | Red `#DC2626` | ✗ octagon | **Batch Recalled** | Show recall reason + type |
| `expired` | Grey `#607D8B` | ⏱ | **Expired Product** | Show expiry date |
| `not_found` | Dark `#111827` | ? | **Unverified Product** | Prompt to report |

### Supply chain status → readable label

| `supplyChainStatus` | Label |
|--------------------|-------|
| `registered` | Registered |
| `in_transit` | In Transit |
| `delivered` | Delivered |
| `dispensed` | Dispensed |
| `recalled` | Recalled |
| `expired` | Expired |
| `flagged` | Flagged |

### Recall type → copy

| `recallType` | Copy |
|-------------|------|
| `voluntary` | Voluntary Recall (initiated by manufacturer) |
| `mandatory` | Mandatory Recall (ordered by regulator) |

---

## Section 6 — Solana Explorer Link

Every genuine verification response includes `explorerUrl`. Display it as a tappable link:

```dart
// explorerUrl is pre-formatted by the backend — just open it
await launchUrl(Uri.parse(result.explorerUrl!));
// Example: https://explorer.solana.com/tx/5Hz9pX...?cluster=devnet
```

On production mainnet the URL will not have `?cluster=devnet`.

---

## Section 7 — Error Codes Reference

| `code` | HTTP | When it occurs | Flutter action |
|--------|------|---------------|----------------|
| `RATE_LIMIT_EXCEEDED` | 429 | Too many scans from one IP | Show "Please wait and try again" |
| `VALIDATION_ERROR` | 400 | Malformed request body (report) | Log locally, fix payload |
| `INTERNAL_ERROR` | 500 | Server error | Show "Service unavailable" retry screen |

Note: `not_found`, `recalled`, `expired`, and `DUPLICATE_SCAN` are all returned as HTTP **200** with `"success": true`. They are **not errors** — they are valid verification outcomes.

---

## Section 8 — Rate Limiting

| Endpoint | Limit |
|---------|-------|
| `GET /verify/:unitSerial` | 200 requests / 15 minutes / IP |
| `POST /verify/report` | Covered by the global API rate limit |

If you receive HTTP 429, display a message and wait before retrying. Do not retry in a tight loop.

```dart
if (e.statusCode == 429) {
  showSnackBar('Too many scans. Please wait a moment and try again.');
  return;
}
```

---

## Section 9 — Complete Service Class

```dart
import 'package:http/http.dart' as http;
import 'dart:convert';

class PharmaChainApiService {
  static const String _base = 'https://your-api-host.com/api/v1';

  // ── Verify a unit QR code ─────────────────────────────────────────────────
  Future<VerifyResult> verifyUnit({
    required String unitSerial,
    required String qrHash,
    double? latitude,
    double? longitude,
  }) async {
    final params = <String, String>{'qrHash': qrHash};
    if (latitude != null)  params['lat'] = latitude.toString();
    if (longitude != null) params['lng'] = longitude.toString();

    final uri = Uri.parse(
      '$_base/verify/${Uri.encodeComponent(unitSerial)}',
    ).replace(queryParameters: params);

    final response = await http.get(
      uri,
      headers: {'Accept': 'application/json'},
    );

    final body = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 429) {
      throw ApiException(
        code: 'RATE_LIMIT_EXCEEDED',
        message: 'Too many requests. Please try again in a few minutes.',
        statusCode: 429,
      );
    }

    if (body['success'] != true) {
      throw ApiException.fromBody(body);
    }

    return VerifyResult.fromJson(body['data'] as Map<String, dynamic>);
  }

  // ── Submit counterfeit report ─────────────────────────────────────────────
  Future<String> submitReport({
    required String scannedPayload,
    required String deviceId,
    double? latitude,
    double? longitude,
  }) async {
    final uri = Uri.parse('$_base/verify/report');
    final payload = <String, dynamic>{
      'scannedPayload': scannedPayload,
      'deviceId': deviceId,
    };
    if (latitude != null)  payload['geoLat'] = latitude;
    if (longitude != null) payload['geoLng'] = longitude;

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(payload),
    );

    final body = jsonDecode(response.body) as Map<String, dynamic>;

    if (body['success'] != true) {
      throw ApiException.fromBody(body);
    }

    return (body['data'] as Map<String, dynamic>)['reportId'] as String;
  }
}
```

---

## Section 10 — Recommended pubspec.yaml Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.2.0
  crypto: ^3.0.3
  device_info_plus: ^10.1.0
  geolocator: ^12.0.0
  mobile_scanner: ^5.2.0    # or qr_code_scanner
  url_launcher: ^6.3.0
```

---

## Section 11 — Checklist Before Release

- [ ] Replace `kApiBase` with your production URL (HTTPS only)
- [ ] Confirm `QR_HMAC_SECRET` on the server has NOT changed since QR codes were printed (rotation invalidates all existing unit QRs)
- [ ] Request location permission only when the user is about to scan (not at app launch)
- [ ] Handle `FormatException` — not every QR code is a PharmaChain QR
- [ ] Handle network timeouts (set `http.Client` timeout ≥ 10s)
- [ ] Test `not_found` path: scan a non-PharmaChain QR → UI should prompt to report
- [ ] Test `recalled` path: have the backend team recall a test batch and scan a unit from it
- [ ] Test `DUPLICATE_SCAN` path: verify the same unit twice → second scan shows warning
- [ ] Verify the Solana Explorer link opens correctly in the device browser
