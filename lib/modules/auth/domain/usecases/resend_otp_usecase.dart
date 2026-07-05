import '../repositories/auth_repository.dart';

class ResendOtpUsecase {
  final AuthRepository _repository;

  const ResendOtpUsecase(this._repository);

  Future<void> execute(String phone) {
    return _repository.resendOtp(phone: phone);
  }
}
