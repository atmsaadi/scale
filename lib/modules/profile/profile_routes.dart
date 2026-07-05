import 'package:go_router/go_router.dart';
import '../../routes/route_names.dart';
import 'presentation/views/profile_page.dart';
import 'presentation/views/settings_page.dart';
import 'presentation/views/delivery_settings_page.dart';
import 'presentation/views/change_password_page.dart';

class ProfileRoutes {
  static final List<RouteBase> routes = [
    GoRoute(
      path: RouteNames.settings,
      builder: (context, state) => const SettingsPage(),
    ),
    GoRoute(
      path: RouteNames.delivery,
      builder: (context, state) => const DeliverySettingsPage(),
    ),
    GoRoute(
      path: RouteNames.profile,
      builder: (context, state) => const ProfilePage(),
    ),
    GoRoute(
      path: RouteNames.changePassword,
      builder: (context, state) => const ChangePasswordPage(),
    ),
  ];
}
