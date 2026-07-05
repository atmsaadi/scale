import '../../domain/entities/store.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource _remoteDatasource;

  const AuthRepositoryImpl(this._remoteDatasource);

  @override
  Future<UserProfile> signInWithPhoneAndPassword(String phone, String password) {
    return _remoteDatasource.signInWithPhoneAndPassword(phone, password);
  }

  @override
  Future<UserProfile> signUpUser({
    required String firstname,
    required String lastname,
    required String phone,
    required String storeName,
    required String password,
    String? address,
  }) {
    return _remoteDatasource.signUpUser(
      firstname: firstname,
      lastname: lastname,
      phone: phone,
      storeName: storeName,
      password: password,
      address: address,
    );
  }

  @override
  Future<UserProfile> verifyOtp({required String phone, required String token}) {
    return _remoteDatasource.verifyOtp(phone: phone, token: token);
  }

  @override
  Future<void> resendOtp({required String phone}) {
    return _remoteDatasource.resendOtp(phone: phone);
  }

  @override
  Future<void> resetPasswordForPhone(String phone) {
    return _remoteDatasource.resetPasswordForPhone(phone);
  }

  @override
  Future<void> signOut() {
    return _remoteDatasource.signOut();
  }

  @override
  Future<UserProfile?> getCurrentUser() {
    return _remoteDatasource.getCurrentUser();
  }

  @override
  Future<Store?> getStoreForUser(String userId) {
    return _remoteDatasource.getStoreForUser(userId);
  }

  @override
  Stream<UserProfile?> get onAuthStateChanged => _remoteDatasource.onAuthStateChanged;
}
