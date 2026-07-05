import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/verify_otp_usecase.dart';
import '../../domain/usecases/resend_otp_usecase.dart';
import '../../domain/usecases/reset_password_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../providers/auth_notifier.dart';
import '../providers/auth_state.dart';
import '../providers/auth_providers.dart';

class AuthController {
  final LoginUsecase _loginUsecase;
  final RegisterUsecase _registerUsecase;
  final VerifyOtpUsecase _verifyOtpUsecase;
  final ResendOtpUsecase _resendOtpUsecase;
  final ResetPasswordUsecase _resetPasswordUsecase;
  final LogoutUsecase _logoutUsecase;
  final AuthNotifier _notifier;

  const AuthController({
    required LoginUsecase loginUsecase,
    required RegisterUsecase registerUsecase,
    required VerifyOtpUsecase verifyOtpUsecase,
    required ResendOtpUsecase resendOtpUsecase,
    required ResetPasswordUsecase resetPasswordUsecase,
    required LogoutUsecase logoutUsecase,
    required AuthNotifier notifier,
  })  : _loginUsecase = loginUsecase,
        _registerUsecase = registerUsecase,
        _verifyOtpUsecase = verifyOtpUsecase,
        _resendOtpUsecase = resendOtpUsecase,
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
      // TEMPORAIRE : On passe directement à l'état Authentifié
      _notifier.updateState(Authenticated(user));
    } catch (e) {
      _notifier.updateState(AuthError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> verifyOtp({required String phone, required String token}) async {
    // Si déjà authentifié, on ne fait rien
    if (_notifier.currentState is Authenticated) return;

    _notifier.updateState(const AuthLoading());
    try {
      final user = await _verifyOtpUsecase.execute(phone: phone, token: token);
      _notifier.updateState(Authenticated(user));
    } catch (e) {
      final errorMsg = e.toString().toLowerCase();
      
      // INGÉNIERIE : Si Supabase dit que le token est invalide/expiré, 
      // il se peut que l'utilisateur soit DÉJÀ confirmé en arrière-plan.
      // On fait une vérification ultime de la session avant d'afficher l'erreur.
      if (errorMsg.contains('expired') || errorMsg.contains('invalid')) {
        try {
          // On attend un tout petit peu pour laisser le stream se mettre à jour
          await Future.delayed(const Duration(milliseconds: 500));
          if (_notifier.currentState is Authenticated) return;
        } catch (_) {}
      }

      // Si on n'est toujours pas authentifié, ALORS on affiche l'erreur
      if (_notifier.currentState is! Authenticated) {
        _notifier.updateState(AuthNeedsVerification(phone));
        _notifier.updateState(AuthError(e.toString().replaceAll('Exception: ', '')));
      }
    }
  }

  Future<void> resendOtp({required String phone}) async {
    try {
      await _resendOtpUsecase.execute(phone);
    } catch (e) {
      _notifier.updateState(AuthError('Erreur lors du renvoi : ${e.toString()}'));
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

final authControllerProvider = Provider<AuthController>((ref) {
  final loginUsecase = ref.watch(loginUsecaseProvider);
  final registerUsecase = ref.watch(registerUsecaseProvider);
  final verifyOtpUsecase = ref.watch(verifyOtpUsecaseProvider);
  final resendOtpUsecase = ref.watch(resendOtpUsecaseProvider);
  final resetPasswordUsecase = ref.watch(resetPasswordUsecaseProvider);
  final logoutUsecase = ref.watch(logoutUsecaseProvider);
  final notifier = ref.read(authNotifierProvider.notifier);
  return AuthController(
    loginUsecase: loginUsecase,
    registerUsecase: registerUsecase,
    verifyOtpUsecase: verifyOtpUsecase,
    resendOtpUsecase: resendOtpUsecase,
    resetPasswordUsecase: resetPasswordUsecase,
    logoutUsecase: logoutUsecase,
    notifier: notifier,
  );
});
