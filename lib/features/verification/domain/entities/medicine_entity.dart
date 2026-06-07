import 'package:equatable/equatable.dart';

class MedicineEntity extends Equatable {
  final String medicineName;
  final String brand;
  final String batchNumber;
  final String manufacturer;
  final String manufacturedDate;
  final String expiryDate;
  final String supplyChainStatus;
  final String? supplyChainStatusDetail;

  const MedicineEntity({
    required this.medicineName,
    required this.brand,
    required this.batchNumber,
    required this.manufacturer,
    required this.manufacturedDate,
    required this.expiryDate,
    required this.supplyChainStatus,
    this.supplyChainStatusDetail,
  });

  @override
  List<Object?> get props => [
        medicineName,
        brand,
        batchNumber,
        manufacturer,
        manufacturedDate,
        expiryDate,
        supplyChainStatus,
        supplyChainStatusDetail,
      ];
}
