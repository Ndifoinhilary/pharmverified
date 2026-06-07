import '../../domain/entities/verification_result_entity.dart';
import 'medicine_model.dart';

class BlockchainProofModel extends BlockchainProofEntity {
  const BlockchainProofModel({
    required super.transactionHash,
    required super.shortHash,
    required super.network,
    required super.proofUrl,
  });

  factory BlockchainProofModel.fromJson(Map<String, dynamic> json) {
    return BlockchainProofModel(
      transactionHash: json['transaction_hash'] as String,
      shortHash: json['short_hash'] as String,
      network: json['network'] as String,
      proofUrl: json['proof_url'] as String,
    );
  }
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
  });

  factory VerificationResultModel.fromJson(Map<String, dynamic> json) {
    final statusStr = json['status'] as String;
    final status = switch (statusStr) {
      'genuine' => VerificationStatus.genuine,
      'counterfeit' => VerificationStatus.counterfeit,
      _ => VerificationStatus.unknown,
    };

    return VerificationResultModel(
      status: status,
      medicine: json['medicine'] != null
          ? MedicineModel.fromJson(
              json['medicine'] as Map<String, dynamic>)
          : null,
      blockchainProof: json['blockchain_proof'] != null
          ? BlockchainProofModel.fromJson(
              json['blockchain_proof'] as Map<String, dynamic>)
          : null,
      scannedBatch: json['scanned_batch'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      geoLocation: json['geo_location'] as String?,
      registryStatus: json['registry_status'] as String?,
    );
  }
}
