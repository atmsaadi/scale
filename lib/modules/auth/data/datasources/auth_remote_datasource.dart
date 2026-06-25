import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_profile_model.dart';
import '../models/store_model.dart';

class AuthRemoteDatasource {
  final SupabaseClient _supabase;

  const AuthRemoteDatasource(this._supabase);

  /// Authenticate using phone and password
  Future<UserProfileModel> signInWithPhoneAndPassword(String phone, String password) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        phone: phone,
        password: password,
      );
      
      final user = response.user;
      if (user == null) {
        throw Exception('Compte introuvable ou mot de passe incorrect.');
      }
      
      return await getUserProfile(user.id);
    } on AuthException catch (e) {
      if (e.message.contains('Invalid login credentials')) {
        throw Exception('Mauvais identifiants de connexion.');
      }
      throw Exception(e.message);
    } catch (e) {
      throw Exception('Erreur de connexion : ${e.toString()}');
    }
  }

  /// Sign up a new user and let Postgres trigger handle profiles and stores inserts
  Future<UserProfileModel> signUpUser({
    required String firstname,
    required String lastname,
    required String phone,
    required String storeName,
    required String password,
    String? address,
  }) async {
    try {
      final response = await _supabase.auth.signUp(
        phone: phone,
        password: password,
        data: {
          'firstname': firstname,
          'lastname': lastname,
          'store_name': storeName,
          'address': address,
          'phone': phone,
        },
      );

      final user = response.user;
      if (user == null) {
        throw Exception('Impossible de créer le compte utilisateur.');
      }

      // The Postgres trigger automatically creates the profile and store.
      // We retrieve and return the user profile directly.
      return await getUserProfile(user.id);
    } on AuthException catch (e) {
      if (e.message.contains('already registered')) {
        throw Exception('Ce numéro de téléphone est déjà associé à un compte.');
      }
      throw Exception(e.message);
    } catch (e) {
      throw Exception('Erreur d\'inscription : ${e.toString()}');
    }
  }

  /// Sends a reset request (future WhatsApp OTP logic placeholder)
  Future<void> resetPasswordForPhone(String phone) async {
    // Standard placeholder simulation for WhatsApp OTP reset mechanism.
    await Future.delayed(const Duration(milliseconds: 800));
  }

  /// Sign out the active user session
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  /// Fetches current active user profile if session exists
  Future<UserProfileModel?> getCurrentUser() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;
    try {
      return await getUserProfile(user.id);
    } catch (_) {
      return null;
    }
  }

  /// Helper to fetch user profile details
  Future<UserProfileModel> getUserProfile(String id) async {
    final data = await _supabase
        .from('profiles')
        .select()
        .eq('id', id)
        .single();
    return UserProfileModel.fromJson(data);
  }

  /// Helper to fetch the store linked to a user
  Future<StoreModel?> getStoreForUser(String userId) async {
    try {
      final data = await _supabase
          .from('stores')
          .select()
          .eq('user_id', userId)
          .single();
      return StoreModel.fromJson(data);
    } catch (_) {
      return null;
    }
  }

  /// Stream of Auth State changes mapped to UserProfileModel
  Stream<UserProfileModel?> get onAuthStateChanged {
    return _supabase.auth.onAuthStateChange.asyncMap((event) async {
      final user = event.session?.user;
      if (user == null) return null;
      try {
        return await getUserProfile(user.id);
      } catch (_) {
        return null;
      }
    });
  }
}
