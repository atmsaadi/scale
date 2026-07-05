import 'package:go_router/go_router.dart';
import '../../routes/route_names.dart';
import 'presentation/views/orders_page.dart';
import 'presentation/views/order_detail_page.dart';

class OrdersRoutes {
  static final List<RouteBase> routes = [
    GoRoute(
      path: RouteNames.orders,
      builder: (context, state) => const OrdersPage(),
    ),
    GoRoute(
      path: RouteNames.orderDetail,
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return OrderDetailPage(orderId: id);
      },
    ),
  ];
}
