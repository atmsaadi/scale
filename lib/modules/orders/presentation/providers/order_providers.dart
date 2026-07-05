import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/providers.dart';
import '../../data/repositories/order_repository_impl.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/order_repository.dart';
import '../controllers/orders_controller.dart';

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return OrderRepositoryImpl(client);
});

final ordersControllerProvider = 
    AsyncNotifierProvider.autoDispose<OrdersController, List<Order>>(() {
  return OrdersController();
});

final ordersFilterProvider = StateProvider<String>((ref) => 'Toutes');
final ordersSearchProvider = StateProvider<String>((ref) => '');

final orderByIdProvider = Provider.autoDispose.family<Order?, String>((ref, id) {
  final orders = ref.watch(ordersControllerProvider).value ?? [];
  try {
    return orders.firstWhere((o) => o.id == id);
  } catch (_) {
    return null;
  }
});

final filteredOrdersProvider = Provider.autoDispose<List<Order>>((ref) {
  final ordersAsync = ref.watch(ordersControllerProvider);
  final filter = ref.watch(ordersFilterProvider);
  final search = ref.watch(ordersSearchProvider).toLowerCase();

  return ordersAsync.when(
    data: (orders) {
      return orders.where((order) {
        final matchesFilter = filter == 'Toutes' || order.status == filter;
        final matchesSearch = order.customerName.toLowerCase().contains(search) || 
            order.productName.toLowerCase().contains(search) ||
            order.customerPhone.contains(search);

        return matchesFilter && matchesSearch;
      }).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});
