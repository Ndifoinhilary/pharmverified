import 'package:equatable/equatable.dart';

import 'medicine_entity.dart';

enum VerificationStatus { genuine, counterfeit, unknown }

class BlockchainProofEntity extends Equatable {
  final String transactionHash;
  final String shortHash;
  final String network;
  final String proofUrl;

  const BlockchainProofEntity({
    required this.transactionHash,
    required this.shortHash,
    required this.network,
    required this.proofUrl,
  });

  @override
  List<Object?> get props => [transactionHash, shortHash, network, proofUrl];
}

class VerificationResultEntity extends Equatable {
  final VerificationStatus status;
  final MedicineEntity? medicine;
  final BlockchainProofEntity? blockchainProof;
  final String scannedBatch;
  final DateTime timestamp;
  final String? geoLocation;
  final String? registryStatus;

  const VerificationResultEntity({
    required this.status,
    this.medicine,
    this.blockchainProof,
    required this.scannedBatch,
    required this.timestamp,
    this.geoLocation,
    this.registryStatus,
  });

  bool get isGenuine => status == VerificationStatus.genuine;
  bool get isCounterfeit => status == VerificationStatus.counterfeit;

  @override
  List<Object?> get props => [
        status,
        medicine,
        blockchainProof,
        scannedBatch,
        timestamp,
        geoLocation,
        registryStatus,
      ];
}
