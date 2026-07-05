import 'package:equatable/equatable.dart';

class DeliveryRate extends Equatable {
  final String id;
  final String storeId;
  final String zoneName;
  final double price;
  final List<String> cities;

  const DeliveryRate({
    required this.id,
    required this.storeId,
    required this.zoneName,
    required this.price,
    required this.cities,
  });

  @override
  List<Object?> get props => [id, storeId, zoneName, price, cities];

  DeliveryRate copyWith({
    String? id,
    String? storeId,
    String? zoneName,
    double? price,
    List<String>? cities,
  }) {
    return DeliveryRate(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      zoneName: zoneName ?? this.zoneName,
      price: price ?? this.price,
      cities: cities ?? this.cities,
    );
  }
}
