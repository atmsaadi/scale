import '../entities/user_profile.dart';
import '../repositories/auth_repository.dart';

class VerifyOtpUsecase {
  final AuthRepository _repository;

  const VerifyOtpUsecase(this._repository);

  Future<UserProfile> execute({required String phone, required String token}) {
    return _repository.verifyOtp(phone: phone, token: token);
  }
}
