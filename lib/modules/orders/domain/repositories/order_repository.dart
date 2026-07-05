import '../entities/order.dart';

abstract class OrderRepository {
  Future<List<Order>> getOrders(String storeId);
  Future<void> updateOrderStatus(String orderId, String status);
}
