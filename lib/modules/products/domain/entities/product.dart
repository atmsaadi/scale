import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final String id;
  final String storeId;
  final String name;
  final String? category;
  final String? description;
  final double price;
  final String? imageUrl;
  final bool isAvailable;
  final int colorsCount;
  final int sizesCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Product({
    required this.id,
    required this.storeId,
    required this.name,
    this.category,
    this.description,
    required this.price,
    this.imageUrl,
    this.isAvailable = true,
    this.colorsCount = 0,
    this.sizesCount = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id, storeId, name, category, description, price, imageUrl, 
        isAvailable, colorsCount, sizesCount, createdAt, updatedAt
      ];
}
