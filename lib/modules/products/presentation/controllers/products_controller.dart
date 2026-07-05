import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../providers/product_providers.dart';
import '../../../profile/presentation/providers/profile_providers.dart';

class ProductsController extends AutoDisposeAsyncNotifier<List<Product>> {
  late final ProductRepository _repository;

  @override
  Future<List<Product>> build() async {
    _repository = ref.watch(productRepositoryProvider);
    
    // We need the store id to fetch products
    final store = await ref.watch(storeSettingsControllerProvider.future);
    return _repository.getProducts(store.id);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => build());
  }

  Future<void> deleteProduct(String id) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _repository.deleteProduct(id);
      return build();
    });
  }
}
