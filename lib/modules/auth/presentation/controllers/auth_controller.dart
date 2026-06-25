import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/reset_password_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../state/auth_notifier.dart';
import '../state/auth_state.dart';
import '../../../../app/providers.dart';

class AuthController {
  final LoginUsecase _loginUsecase;
  final RegisterUsecase _registerUsecase;
  final ResetPasswordUsecase _resetPasswordUsecase;
  final LogoutUsecase _logoutUsecase;
  final AuthNotifier _notifier;

  const AuthController({
    required LoginUsecase loginUsecase,
    required RegisterUsecase registerUsecase,
    required ResetPasswordUsecase resetPasswordUsecase,
    required LogoutUsecase logoutUsecase,
    required AuthNotifier notifier,
  })  : _loginUsecase = loginUsecase,
        _registerUsecase = registerUsecase,
        _resetPasswordUsecase = resetPasswordUsecase,
        _logoutUsecase = logoutUsecase,
        _notifier = notifier;

  Future<void> login(String phone, String password) async {
    _notifier.updateState(const AuthLoading());
    try {
      final user = await _loginUsecase.execute(phone, password);
      _notifier.updateState(Authenticated(user));
    } catch (e) {
      _notifier.updateState(AuthError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> register({
    required String firstname,
    required String lastname,
    required String phone,
    required String storeName,
    required String password,
    String? address,
  }) async {
    _notifier.updateState(const AuthLoading());
    try {
      final user = await _registerUsecase.execute(
        firstname: firstname,
        lastname: lastname,
        phone: phone,
        storeName: storeName,
        password: password,
        address: address,
      );
      _notifier.updateState(Authenticated(user));
    } catch (e) {
      _notifier.updateState(AuthError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> resetPassword(String phone) async {
    _notifier.updateState(const AuthLoading());
    try {
      await _resetPasswordUsecase.execute(phone);
      _notifier.updateState(const Unauthenticated());
    } catch (e) {
      _notifier.updateState(AuthError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> logout() async {
    _notifier.updateState(const AuthLoading());
    try {
      await _logoutUsecase.execute();
      _notifier.updateState(const Unauthenticated());
    } catch (e) {
      _notifier.updateState(AuthError(e.toString().replaceAll('Exception: ', '')));
    }
  }
}

// Provider for AuthController
final authControllerProvider = Provider<AuthController>((ref) {
  final loginUsecase = ref.watch(loginUsecaseProvider);
  final registerUsecase = ref.watch(registerUsecaseProvider);
  final resetPasswordUsecase = ref.watch(resetPasswordUsecaseProvider);
  final logoutUsecase = ref.watch(logoutUsecaseProvider);
  final notifier = ref.read(authNotifierProvider.notifier);

  return AuthController(
    loginUsecase: loginUsecase,
    registerUsecase: registerUsecase,
    resetPasswordUsecase: resetPasswordUsecase,
    logoutUsecase: logoutUsecase,
    notifier: notifier,
  );
});
