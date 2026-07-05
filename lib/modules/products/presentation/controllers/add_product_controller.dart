import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/attribute.dart';
import '../../domain/entities/variant_group.dart';
import '../../domain/entities/variant_combination.dart';

class AddProductState extends Equatable {
  final String name;
  final String? category;
  final String description;
  final double price;
  final double? promoPrice;
  final List<File> images;
  final bool hasVariants;
  final List<ProductAttribute> attributes;
  final List<VariantGroup> variantGroups;
  final bool isDeliveryEnabled;
  final bool isLoading;

  const AddProductState({
    this.name = '',
    this.category,
    this.description = '',
    this.price = 0,
    this.promoPrice,
    this.images = const [],
    this.hasVariants = false,
    this.attributes = const [],
    this.variantGroups = const [],
    this.isDeliveryEnabled = true,
    this.isLoading = false,
  });

  AddProductState copyWith({
    String? name,
    String? category,
    String? description,
    double? price,
    double? promoPrice,
    List<File>? images,
    bool? hasVariants,
    List<ProductAttribute>? attributes,
    List<VariantGroup>? variantGroups,
    bool? isDeliveryEnabled,
    bool? isLoading,
  }) {
    return AddProductState(
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      price: price ?? this.price,
      promoPrice: promoPrice ?? this.promoPrice,
      images: images ?? this.images,
      hasVariants: hasVariants ?? this.hasVariants,
      attributes: attributes ?? this.attributes,
      variantGroups: variantGroups ?? this.variantGroups,
      isDeliveryEnabled: isDeliveryEnabled ?? this.isDeliveryEnabled,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [
        name,
        category,
        description,
        price,
        promoPrice,
        images,
        hasVariants,
        attributes,
        variantGroups,
        isDeliveryEnabled,
        isLoading
      ];
}

class AddProductController extends StateNotifier<AddProductState> {
  AddProductController() : super(const AddProductState());

  void updateName(String val) {
    state = state.copyWith(name: val);
    if (val.toLowerCase().contains('nike') || val.toLowerCase().contains('adidas') || val.toLowerCase().contains('shoe')) {
      state = state.copyWith(category: 'Baskets');
    }
  }

  void updateCategory(String? val) => state = state.copyWith(category: val);

  void updateDescription(String val) => state = state.copyWith(description: val);
  void updatePrice(double val) => state = state.copyWith(price: val);
  void updatePromoPrice(double? val) => state = state.copyWith(promoPrice: val);
  void toggleHasVariants(bool val) => state = state.copyWith(hasVariants: val);
  void toggleDelivery(bool val) => state = state.copyWith(isDeliveryEnabled: val);

  void addImage(File file) {
    if (state.images.length < 4) state = state.copyWith(images: [...state.images, file]);
  }

  void removeImage(int index) {
    final newImages = [...state.images];
    newImages.removeAt(index);
    state = state.copyWith(images: newImages);
  }

  void generateDescription() {
    if (state.name.isEmpty) return;
    state = state.copyWith(
      description: "Découvrez notre nouveau modèle ${state.name}. Un mélange parfait de style et de confort, idéal pour votre quotidien. Qualité premium garantie.",
    );
  }

  void addAttribute(ProductAttribute attr) {
    state = state.copyWith(attributes: [...state.attributes, attr]);
  }

  void removeAttribute(String id) {
    state = state.copyWith(
      attributes: state.attributes.where((a) => a.id != id).toList(),
      variantGroups: [], // Reset variants if structure changes
    );
  }

  void createGroup({required String primaryValue, required Map<String, List<String>> others}) {
    final primaryAttrName = state.attributes.first.name;
    final List<VariantCombination> variants = [];

    void generate(int index, Map<String, String> currentMap) {
      if (index == state.attributes.length) {
        variants.add(VariantCombination(
          id: const Uuid().v4(),
          attributeValues: Map.from(currentMap),
        ));
        return;
      }

      final attr = state.attributes[index];
      final selections = others[attr.name] ?? [];
      for (var val in selections) {
        generate(index + 1, {...currentMap, attr.name: val});
      }
    }

    generate(1, {primaryAttrName: primaryValue});

    final newGroup = VariantGroup(
      id: const Uuid().v4(),
      title: primaryValue,
      variants: variants,
    );

    state = state.copyWith(variantGroups: [...state.variantGroups, newGroup]);
  }

  void updateGroup(VariantGroup updated) {
    state = state.copyWith(
      variantGroups: state.variantGroups.map((g) => g.id == updated.id ? updated : g).toList(),
    );
  }

  void removeGroup(String id) {
    state = state.copyWith(
      variantGroups: state.variantGroups.where((g) => g.id != id).toList(),
    );
  }

  void updateGroupStock(String groupId, int stock) {
    state = state.copyWith(
      variantGroups: state.variantGroups.map((g) {
        if (g.id == groupId) {
          return g.copyWith(
            variants: g.variants.map((v) => v.copyWith(stock: stock)).toList(),
          );
        }
        return g;
      }).toList(),
    );
  }
}

final addProductControllerProvider = StateNotifierProvider.autoDispose<AddProductController, AddProductState>((ref) {
  return AddProductController();
});
