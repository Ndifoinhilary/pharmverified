import '../../domain/entities/verification_result_entity.dart';
import 'medicine_model.dart';

class BlockchainProofModel extends BlockchainProofEntity {
  const BlockchainProofModel({
    required super.txSignature,
    required super.explorerUrl,
  });
}

class VerificationResultModel extends VerificationResultEntity {
  const VerificationResultModel({
    required super.status,
    super.medicine,
    super.blockchainProof,
    required super.scannedBatch,
    required super.timestamp,
    super.geoLocation,
    super.registryStatus,
    super.warning,
    super.warningMessage,
    super.dispensedAt,
    super.dispensedAtOrg,
    super.recallReason,
    super.recallType,
  });

  factory VerificationResultModel.fromJson(
    Map<String, dynamic> json, {
    required String scannedValue,
    required DateTime timestamp,
    String? geoLocation,
  }) {
    final statusStr = json['status'] as String;
    final status = switch (statusStr) {
      'genuine' => VerificationStatus.genuine,
      'recalled' => VerificationStatus.recalled,
      'expired' => VerificationStatus.expired,
      _ => VerificationStatus.notFound,
    };

    MedicineModel? medicine;
    if (status != VerificationStatus.notFound) {
      medicine = MedicineModel.fromJson(json);
    }

    BlockchainProofModel? blockchainProof;
    final txSig = json['txSignature'] as String?;
    final explorerUrl = json['explorerUrl'] as String?;
    if (txSig != null && explorerUrl != null) {
      blockchainProof = BlockchainProofModel(
        txSignature: txSig,
        explorerUrl: explorerUrl,
      );
    }

    final registryStatus = switch (status) {
      VerificationStatus.recalled => 'Recalled',
      VerificationStatus.expired => 'Expired',
      VerificationStatus.notFound => 'Entry Not Found',
      _ => null,
    };

    return VerificationResultModel(
      status: status,
      medicine: medicine,
      blockchainProof: blockchainProof,
      scannedBatch: scannedValue,
      timestamp: timestamp,
      geoLocation: geoLocation,
      registryStatus: registryStatus,
      warning: json['warning'] as String?,
      warningMessage: json['warningMessage'] as String?,
      dispensedAt: json['dispensedAt'] as String?,
      dispensedAtOrg: json['dispensedAtOrg'] as String?,
      recallReason: json['recallReason'] as String?,
      recallType: json['recallType'] as String?,
    );
  }
}
