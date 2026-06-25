import '../repositories/auth_repository.dart';

class ResetPasswordUsecase {
  final AuthRepository _repository;

  const ResetPasswordUsecase(this._repository);

  Future<void> execute(String phone) {
    return _repository.resetPasswordForPhone(phone);
  }
}
