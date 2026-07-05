import '../../domain/entities/delivery_rate.dart';

class DeliveryRateModel extends DeliveryRate {
  const DeliveryRateModel({
    required super.id,
    required super.storeId,
    required super.zoneName,
    required super.price,
    required super.cities,
  });

  factory DeliveryRateModel.fromJson(Map<String, dynamic> json) {
    return DeliveryRateModel(
      id: json['id'],
      storeId: json['store_id'],
      zoneName: json['zone_name'],
      price: (json['price'] as num).toDouble(),
      cities: List<String>.from(json['cities'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'store_id': storeId,
      'zone_name': zoneName,
      'price': price,
      'cities': cities,
    };
  }
}
