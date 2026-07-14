abstract final class AppStrings {
  static const String appName = 'VeriPharma';
  static const String tagline = 'Scan any medicine to verify it is genuine.';
  static const String protectedBy =
      'Protected by PharmaChain Blockchain Technology';

  static const String scanQrCode = 'Scan QR Code';
  static const String enterBatchManually = 'Enter unit serial manually';

  static const String scanTitle = 'Scan QR Code';
  static const String scanInstruction =
      'Point at the QR code on the medicine packaging.';
  static const String keepCodeInFrame = 'KEEP THE CODE WITHIN THE FRAME';
  static const String upload = 'Upload';
  static const String enterCode = 'Enter Code';

  static const String genuineMedicine = 'GENUINE MEDICINE';
  static const String genuineDescription =
      'This product has been verified against pharmaceutical records.';
  static const String productDetails = 'Product Details';
  static const String verifiedSecure = 'Verified Secure';
  static const String medicineName = 'Medicine Name';
  static const String brand = 'Brand';
  static const String batchNumber = 'Batch Number';
  static const String manufacturer = 'Manufacturer';
  static const String manufacturedDate = 'Manufactured Date';
  static const String expiryDate = 'Expiry Date';
  static const String supplyChainStatus = 'Supply Chain Status';
  static const String scanAnother = 'Scan Another';
  static const String reportProblem = 'Report a Problem';
  static const String viewImmutableProof = 'View immutable proof';
  static const String verifiedOnBlockchain = 'Verified on Solana Blockchain';

  static const String warningTitle =
      'WARNING: CANNOT\nVERIFY THIS\nMEDICINE.';
  static const String warningDescription =
      'This product was not found in our blockchain registry. Do not consume it.';
  static const String verificationDetails = 'Verification Details';
  static const String scannedBatch = 'Scanned Batch';
  static const String timestamp = 'Timestamp';
  static const String geoLocation = 'Geo-location';
  static const String registryStatus = 'Registry Status';
  static const String entryNotFound = 'Entry Not Found';
  static const String immediateSteps = 'IMMEDIATE STEPS';
  static const String reportThisProduct = 'Report This Product';
  static const String detectedNearLocation = 'Detected Near Your Location';

  static const String step1 =
      'Keep the packaging for evidence but do not use the contents.';
  static const String step2 =
      'Reporting this helps prevent counterfeit medicine distribution.';
  static const String step3 =
      'Contact your pharmacist immediately for a genuine replacement.';

  static const String navScan = 'Scan';
  static const String navHistory = 'History';
  static const String navAlerts = 'Alerts';
  static const String navSettings = 'Settings';

  static const String historyTitle = 'Scan History';
  static const String noHistory = 'No scan history yet';
  static const String noHistorySubtitle =
      'Your verification scans will appear here.';

  static const String alertsTitle = 'Alerts';
  static const String noAlerts = 'No alerts';
  static const String noAlertsSubtitle =
      'Counterfeit alerts in your area will appear here.';

  static const String settingsTitle = 'Settings';

  static const String enterBatchNumber = 'Enter Unit Serial';
  static const String batchNumberHint = 'e.g. GSK-2024-001-UNIT00001';
  static const String verify = 'Verify';
  static const String cancel = 'Cancel';

  static const String networkError =
      'Network error. Please check your connection.';
  static const String serverError = 'Server error. Please try again later.';
  static const String unknownError = 'An unknown error occurred.';
  static const String scanError = 'Failed to scan QR code. Please try again.';
  static const String verifying = 'Verifying...';

  // Recalled
  static const String recalledTitle = 'BATCH RECALLED';
  static const String recalledDescription =
      'This product has been recalled. Do not use it.';
  static const String recallReason = 'Recall Reason';
  static const String recallType = 'Recall Type';
  static const String recallTypeVoluntary =
      'Voluntary Recall (initiated by manufacturer)';
  static const String recallTypeMandatory =
      'Mandatory Recall (ordered by regulator)';

  // Expired
  static const String expiredTitle = 'EXPIRED PRODUCT';
  static const String expiredDescription =
      'This product has passed its expiry date. Do not use it.';

  // Duplicate scan warning
  static const String duplicateScanTitle = 'POSSIBLE COPIED QR';
  static const String duplicateScanDescription =
      'This QR code has already been scanned. There may be a copied product in circulation.';

  // Report submitted
  static const String reportSubmitted = 'Report submitted. Thank you.';
  static const String reportFailed = 'Failed to submit report. Please try again.';
}
