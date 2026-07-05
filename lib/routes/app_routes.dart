import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../modules/auth/auth_routes.dart';
import '../modules/profile/profile_routes.dart';
import '../modules/products/products_routes.dart';
import '../modules/orders/orders_routes.dart';
import '../modules/ai/ai_routes.dart';
import '../modules/auth/presentation/providers/auth_notifier.dart';
import '../modules/auth/presentation/providers/auth_state.dart';
import 'route_names.dart';

/// Un ChangeNotifier qui écoute l'état d'authentification Riverpod.
class RouterNotifier extends ChangeNotifier {
  void update() {
    notifyListeners();
  }
}

final routerNotifierProvider = Provider<RouterNotifier>((ref) {
  final notifier = RouterNotifier();
  ref.listen<AuthState>(
    authNotifierProvider,
    (previous, next) => notifier.update(),
  );
  return notifier;
});

final routerProvider = Provider<GoRouter>((ref) {
  final listenable = ref.watch(routerNotifierProvider);

  return GoRouter(
    initialLocation: RouteNames.login,
    debugLogDiagnostics: true,
    refreshListenable: listenable,
    routes: [
      ...AuthRoutes.routes,
      ...ProfileRoutes.routes,
      ...ProductsRoutes.routes,
      ...OrdersRoutes.routes,
      ...AiRoutes.routes,
    ],
    redirect: (context, state) {
      final authState = ref.read(authNotifierProvider);
      final path = state.matchedLocation;

      // 1. BESOIN DE VÉRIFICATION
      if (authState is AuthNeedsVerification) {
        if (path != RouteNames.verifyOtp) {
          final phone = Uri.encodeComponent(authState.phone);
          return '${RouteNames.verifyOtp}?phone=$phone';
        }
        return null;
      }

      // 2. AUTHENTIFIÉ
      if (authState is Authenticated) {
        if (path == RouteNames.login || path == RouteNames.register || path == RouteNames.verifyOtp) {
          return RouteNames.home;
        }
        return null;
      }

      // 3. NON CONNECTÉ
      final isAuthPath = path == RouteNames.login || 
                         path == RouteNames.register || 
                         path == RouteNames.forgotPassword || 
                         path == RouteNames.verifyOtp;

      if (!isAuthPath) {
        return RouteNames.login;
      }

      return null;
    },
  );
});
