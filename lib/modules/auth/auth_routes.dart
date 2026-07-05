import 'package:go_router/go_router.dart';
import '../../routes/route_names.dart';
import 'presentation/views/login_page.dart';
import 'presentation/views/register_page.dart';
import 'presentation/views/otp_verification_page.dart';
import 'presentation/views/forgot_password_page.dart';
import 'presentation/views/home_page.dart';

class AuthRoutes {
  static final List<RouteBase> routes = [
    GoRoute(
      path: RouteNames.login,
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: RouteNames.register,
      builder: (context, state) => const RegisterPage(),
    ),
    GoRoute(
      path: RouteNames.verifyOtp,
      builder: (context, state) {
        final phone = state.uri.queryParameters['phone'] ?? '';
        return OtpVerificationPage(phone: phone);
      },
    ),
    GoRoute(
      path: RouteNames.forgotPassword,
      builder: (context, state) => const ForgotPasswordPage(),
    ),
    GoRoute(
      path: RouteNames.home,
      builder: (context, state) => const HomePage(),
    ),
  ];
}
