import '../entities/user_profile.dart';
import '../entities/store.dart';

abstract class AuthRepository {
  /// Signs in a user using their phone number and password.
  Future<UserProfile> signInWithPhoneAndPassword(String phone, String password);

  /// Registers a new user, their profile, and their store.
  Future<UserProfile> signUpUser({
    required String firstname,
    required String lastname,
    required String phone,
    required String storeName,
    required String password,
    String? address,
  });

  /// Verifies a phone number with an OTP token.
  Future<UserProfile> verifyOtp({required String phone, required String token});

  /// Resends the OTP token to the user's phone.
  Future<void> resendOtp({required String phone});

  /// Sends a password reset request (WhatsApp OTP placeholder).
  Future<void> resetPasswordForPhone(String phone);

  /// Signs out the current authenticated user.
  Future<void> signOut();

  /// Gets the currently authenticated user's profile, if any.
  Future<UserProfile?> getCurrentUser();

  /// Gets the store associated with the given user.
  Future<Store?> getStoreForUser(String userId);

  /// Stream of user profile changes when authentication state changes.
  Stream<UserProfile?> get onAuthStateChanged;
}
