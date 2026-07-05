import 'package:equatable/equatable.dart';

class ProductAttribute extends Equatable {
  final String id;
  final String name;
  final List<String> values;

  const ProductAttribute({
    required this.id,
    required this.name,
    required this.values,
  });

  @override
  List<Object?> get props => [id, name, values];

  ProductAttribute copyWith({
    String? id,
    String? name,
    List<String>? values,
  }) {
    return ProductAttribute(
      id: id ?? this.id,
      name: name ?? this.name,
      values: values ?? this.values,
    );
  }
}
