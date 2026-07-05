import 'package:equatable/equatable.dart';

class Order extends Equatable {
  final String id;
  final String storeId;
  final String productName;
  final String? productImageUrl;
  final String? variantDetails;
  final String customerName;
  final String customerPhone;
  final String customerAddress;
  final String city;
  final double subtotal;
  final double deliveryFee;
  final double discount;
  final double totalPrice;
  final int quantity;
  final double unitPrice;
  final String paymentMethod;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Order({
    required this.id,
    required this.storeId,
    required this.productName,
    this.productImageUrl,
    this.variantDetails,
    required this.customerName,
    required this.customerPhone,
    required this.customerAddress,
    required this.city,
    required this.subtotal,
    required this.deliveryFee,
    required this.discount,
    required this.totalPrice,
    required this.quantity,
    required this.unitPrice,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id, storeId, productName, productImageUrl, variantDetails,
        customerName, customerPhone, customerAddress, city, subtotal, 
        deliveryFee, discount, totalPrice, quantity, unitPrice,
        paymentMethod, status, createdAt, updatedAt
      ];
}
