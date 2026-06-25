import '../entities/user_profile.dart';
import '../repositories/auth_repository.dart';

class RegisterUsecase {
  final AuthRepository _repository;

  const RegisterUsecase(this._repository);

  Future<UserProfile> execute({
    required String firstname,
    required String lastname,
    required String phone,
    required String storeName,
    required String password,
    String? address,
  }) {
    return _repository.signUpUser(
      firstname: firstname,
      lastname: lastname,
      phone: phone,
      storeName: storeName,
      password: password,
      address: address,
    );
  }
}
