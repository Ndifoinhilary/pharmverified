import '../../domain/entities/medicine_entity.dart';

class MedicineModel extends MedicineEntity {
  const MedicineModel({
    required super.medicineName,
    required super.brand,
    required super.batchNumber,
    required super.manufacturer,
    required super.manufacturedDate,
    required super.expiryDate,
    required super.supplyChainStatus,
    super.supplyChainStatusDetail,
  });

  factory MedicineModel.fromJson(Map<String, dynamic> json) {
    return MedicineModel(
      medicineName: json['productName'] as String? ?? '',
      brand: json['brand'] as String? ?? '',
      batchNumber: json['batchId'] as String? ?? '',
      manufacturer: json['manufacturer'] as String? ?? '',
      manufacturedDate: json['manufactureDate'] as String? ?? '',
      expiryDate: json['expiryDate'] as String? ?? '',
      supplyChainStatus: json['supplyChainStatus'] as String? ?? '',
      supplyChainStatusDetail: null,
    );
  }
}
