import 'package:equatable/equatable.dart';

import 'medicine_entity.dart';

enum VerificationStatus { genuine, recalled, expired, notFound }

class BlockchainProofEntity extends Equatable {
  final String txSignature;
  final String explorerUrl;

  const BlockchainProofEntity({
    required this.txSignature,
    required this.explorerUrl,
  });

  String get shortHash => txSignature.length > 16
      ? '${txSignature.substring(0, 8)}...${txSignature.substring(txSignature.length - 8)}'
      : txSignature;

  @override
  List<Object?> get props => [txSignature, explorerUrl];
}

class VerificationResultEntity extends Equatable {
  final VerificationStatus status;
  final MedicineEntity? medicine;
  final BlockchainProofEntity? blockchainProof;
  final String scannedBatch;
  final DateTime timestamp;
  final String? geoLocation;
  final String? registryStatus;

  // Duplicate scan warning — status is still genuine
  final String? warning;
  final String? warningMessage;
  final String? dispensedAt;
  final String? dispensedAtOrg;

  // Recalled
  final String? recallReason;
  final String? recallType;

  const VerificationResultEntity({
    required this.status,
    this.medicine,
    this.blockchainProof,
    required this.scannedBatch,
    required this.timestamp,
    this.geoLocation,
    this.registryStatus,
    this.warning,
    this.warningMessage,
    this.dispensedAt,
    this.dispensedAtOrg,
    this.recallReason,
    this.recallType,
  });

  bool get isGenuine => status == VerificationStatus.genuine;
  bool get isDuplicateScan => warning == 'DUPLICATE_SCAN';

  @override
  List<Object?> get props => [
        status,
        medicine,
        blockchainProof,
        scannedBatch,
        timestamp,
        geoLocation,
        registryStatus,
        warning,
        warningMessage,
        dispensedAt,
        dispensedAtOrg,
        recallReason,
        recallType,
      ];
}
