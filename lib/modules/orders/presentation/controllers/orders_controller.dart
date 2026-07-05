import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/order_repository.dart';
import '../providers/order_providers.dart';
import '../../../profile/presentation/providers/profile_providers.dart';

class OrdersController extends AutoDisposeAsyncNotifier<List<Order>> {
  late final OrderRepository _repository;

  @override
  Future<List<Order>> build() async {
    _repository = ref.watch(orderRepositoryProvider);
    final store = await ref.watch(storeSettingsControllerProvider.future);
    return _repository.getOrders(store.id);
  }

  Future<void> updateStatus(String orderId, String status) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _repository.updateOrderStatus(orderId, status);
      return build();
    });
  }
}
