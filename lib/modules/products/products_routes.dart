import 'package:go_router/go_router.dart';
import '../../routes/route_names.dart';
import 'presentation/views/products_page.dart';
import 'presentation/views/add_product_page.dart';

class ProductsRoutes {
  static final List<RouteBase> routes = [
    GoRoute(
      path: RouteNames.products,
      builder: (context, state) => const ProductsPage(),
    ),
    GoRoute(
      path: RouteNames.addProduct,
      builder: (context, state) => const AddProductPage(),
    ),
  ];
}
