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
      medicineName: json['medicine_name'] as String,
      brand: json['brand'] as String,
      batchNumber: json['batch_number'] as String,
      manufacturer: json['manufacturer'] as String,
      manufacturedDate: json['manufactured_date'] as String,
      expiryDate: json['expiry_date'] as String,
      supplyChainStatus: json['supply_chain_status'] as String,
      supplyChainStatusDetail:
          json['supply_chain_status_detail'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'medicine_name': medicineName,
        'brand': brand,
        'batch_number': batchNumber,
        'manufacturer': manufacturer,
        'manufactured_date': manufacturedDate,
        'expiry_date': expiryDate,
        'supply_chain_status': supplyChainStatus,
        'supply_chain_status_detail': supplyChainStatusDetail,
      };
}
