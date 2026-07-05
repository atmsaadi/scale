import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/providers.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../controllers/products_controller.dart';

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return ProductRepositoryImpl(client);
});

final productsControllerProvider = 
    AsyncNotifierProvider.autoDispose<ProductsController, List<Product>>(() {
  return ProductsController();
});

final productsFilterProvider = StateProvider<String>((ref) => 'Tous');
final productsSearchProvider = StateProvider<String>((ref) => '');

final filteredProductsProvider = Provider.autoDispose<List<Product>>((ref) {
  final productsAsync = ref.watch(productsControllerProvider);
  final filter = ref.watch(productsFilterProvider);
  final search = ref.watch(productsSearchProvider).toLowerCase();

  return productsAsync.when(
    data: (products) {
      return products.where((product) {
        final matchesFilter = filter == 'Tous' || 
            (filter == 'Disponibles' && product.isAvailable) ||
            (filter == 'Rupture' && !product.isAvailable) ||
            (product.category == filter);
            
        final matchesSearch = product.name.toLowerCase().contains(search) || 
            (product.category?.toLowerCase().contains(search) ?? false);

        return matchesFilter && matchesSearch;
      }).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});
