import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../modules/auth/presentation/pages/login_page.dart';
import '../modules/auth/presentation/pages/register_page.dart';
import '../modules/auth/presentation/pages/forgot_password_page.dart';
import '../modules/auth/presentation/pages/home_page.dart';
import '../modules/auth/presentation/state/auth_notifier.dart';
import '../modules/auth/presentation/state/auth_state.dart';
import 'route_names.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Watching the authNotifierProvider will cause the router to rebuild 
  // whenever the authentication state changes, triggering redirection.
  final authState = ref.watch(authNotifierProvider);

  return GoRouter(
    initialLocation: RouteNames.login,
    debugLogDiagnostics: true,
    routes: [
      GoRoute(
        path: RouteNames.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: RouteNames.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: RouteNames.forgotPassword,
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: RouteNames.home,
        builder: (context, state) => const HomePage(),
      ),
    ],
    redirect: (context, state) {
      final isLoggedIn = authState is Authenticated;
      final isGoingToAuth = state.matchedLocation == RouteNames.login ||
          state.matchedLocation == RouteNames.register ||
          state.matchedLocation == RouteNames.forgotPassword;

      if (!isLoggedIn) {
        // User is not authenticated: only allow accessing auth paths
        if (isGoingToAuth) return null;
        return RouteNames.login;
      } else {
        // User is authenticated: redirect auth paths to home
        if (isGoingToAuth) return RouteNames.home;
        return null;
      }
    },
  );
});
