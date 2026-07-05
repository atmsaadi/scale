import 'package:go_router/go_router.dart';
import '../../routes/route_names.dart';
import 'presentation/views/ai_config_page.dart';

class AiRoutes {
  static final List<RouteBase> routes = [
    GoRoute(
      path: RouteNames.aiConfig,
      builder: (context, state) => const AiConfigPage(),
    ),
  ];
}
