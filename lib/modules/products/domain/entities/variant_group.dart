import 'dart:io';
import 'package:equatable/equatable.dart';
import 'variant_combination.dart';

class VariantGroup extends Equatable {
  final String id;
  final String title; // e.g., "Vert - Édition Limitée"
  final List<File> images;
  final double? priceOverride; // null = hérite du produit
  final List<VariantCombination> variants;

  const VariantGroup({
    required this.id,
    required this.title,
    this.images = const [],
    this.priceOverride,
    this.variants = const [],
  });

  VariantGroup copyWith({
    String? title,
    List<File>? images,
    double? priceOverride,
    List<VariantCombination>? variants,
    bool clearPrice = false,
  }) {
    return VariantGroup(
      id: id,
      title: title ?? this.title,
      images: images ?? this.images,
      priceOverride: clearPrice ? null : (priceOverride ?? this.priceOverride),
      variants: variants ?? this.variants,
    );
  }

  @override
  List<Object?> get props => [id, title, images, priceOverride, variants];
}
