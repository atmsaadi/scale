import '../../domain/entities/order.dart';

class OrderModel extends Order {
  const OrderModel({
    required super.id,
    required super.storeId,
    required super.productName,
    super.productImageUrl,
    super.variantDetails,
    required super.customerName,
    required super.customerPhone,
    required super.customerAddress,
    required super.city,
    required super.subtotal,
    required super.deliveryFee,
    required super.discount,
    required super.totalPrice,
    required super.quantity,
    required super.unitPrice,
    required super.paymentMethod,
    required super.status,
    required super.createdAt,
    required super.updatedAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as String,
      storeId: json['store_id'] as String,
      productName: json['product_name'] as String,
      productImageUrl: json['product_image_url'] as String?,
      variantDetails: json['variant_details'] as String?,
      customerName: json['customer_name'] as String,
      customerPhone: json['customer_phone'] as String,
      customerAddress: json['customer_address'] as String? ?? 'Adresse non spécifiée',
      city: json['city'] as String,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
      deliveryFee: (json['delivery_fee'] as num?)?.toDouble() ?? 0,
      discount: (json['discount'] as num?)?.toDouble() ?? 0,
      totalPrice: (json['total_price'] as num).toDouble(),
      quantity: json['quantity'] as int? ?? 1,
      unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0,
      paymentMethod: json['payment_method'] as String? ?? 'Espèces à la livraison',
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'store_id': storeId,
      'product_name': productName,
      'product_image_url': productImageUrl,
      'variant_details': variantDetails,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'customer_address': customerAddress,
      'city': city,
      'subtotal': subtotal,
      'delivery_fee': deliveryFee,
      'discount': discount,
      'total_price': totalPrice,
      'quantity': quantity,
      'unit_price': unitPrice,
      'payment_method': paymentMethod,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
