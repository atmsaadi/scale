import 'package:equatable/equatable.dart';

class VariantCombination extends Equatable {
  final String id;
  final Map<String, String> attributeValues;
  final double? priceOverride; // rare, null = hérite du groupe
  final int stock;
  final bool isAvailable;

  const VariantCombination({
    required this.id,
    required this.attributeValues,
    this.priceOverride,
    this.stock = 0,
    this.isAvailable = true,
  });

  String get title => attributeValues.values.join(' / ');

  VariantCombination copyWith({
    double? priceOverride,
    int? stock,
    bool? isAvailable,
    bool clearPrice = false,
  }) {
    return VariantCombination(
      id: id,
      attributeValues: attributeValues,
      priceOverride: clearPrice ? null : (priceOverride ?? this.priceOverride),
      stock: stock ?? this.stock,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }

  @override
  List<Object?> get props => [id, attributeValues, priceOverride, stock, isAvailable];
}
