import '../entities/user_profile.dart';
import '../repositories/auth_repository.dart';

class LoginUsecase {
  final AuthRepository _repository;

  const LoginUsecase(this._repository);

  Future<UserProfile> execute(String phone, String password) {
    return _repository.signInWithPhoneAndPassword(phone, password);
  }
}
