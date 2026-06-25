import '../repositories/auth_repository.dart';

class LogoutUsecase {
  final AuthRepository _repository;

  const LogoutUsecase(this._repository);

  Future<void> execute() {
    return _repository.signOut();
  }
}
