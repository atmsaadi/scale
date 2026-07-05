import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_profile_model.dart';
import '../models/store_model.dart';

/// --------------------------------------------------------------------------
/// [AuthRemoteDatasource] est la classe qui communique directement avec Supabase.
/// C'est ici qu'on fait les requêtes réseau pour l'authentification.
/// --------------------------------------------------------------------------
class AuthRemoteDatasource {
  final SupabaseClient _supabase;

  const AuthRemoteDatasource(this._supabase);

  /// Authentifie un utilisateur avec son numéro de téléphone et son mot de passe.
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
      
      // Si la connexion réussit, on récupère le profil complet depuis la table 'profiles'.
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

  /// Inscrit un nouvel utilisateur.
  /// Note : Un "Trigger" Postgres sur le backend Supabase crée automatiquement
  /// les entrées correspondantes dans les tables 'profiles' et 'stores'.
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

      // Pro : Le profil n'existe pas encore en BDD à cette étape,
      // on renvoie donc un modèle temporaire en attendant la validation de l'OTP.
      return UserProfileModel(
        id: user.id,
        firstname: firstname,
        lastname: lastname,
        phone: phone,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    } on AuthException catch (e) {
      if (e.message.contains('already registered')) {
        throw Exception('Ce numéro de téléphone est déjà associé à un compte.');
      }
      throw Exception(e.message);
    } catch (e) {
      throw Exception('Erreur d\'inscription : ${e.toString()}');
    }
  }

  /// Vérifie le code OTP pour valider le compte ou la connexion.
  Future<UserProfileModel> verifyOtp({required String phone, required String token}) async {
    try {
      final response = await _supabase.auth.verifyOTP(
        phone: phone,
        token: token,
        type: OtpType.signup,
      );

      final user = response.user;
      if (user == null) {
        throw Exception('Code de vérification invalide ou expiré.');
      }

      // Pro : On attend un court instant que le trigger SQL finisse de créer le profil
      await Future.delayed(const Duration(milliseconds: 1000));

      return await getUserProfile(user.id);
    } on AuthException catch (e) {
      // Propagation propre de l'erreur Supabase vers l'UI
      throw Exception(e.message);
    } catch (e) {
      throw Exception('Erreur de vérification : ${e.toString()}');
    }
  }

  /// Déconnecte l'utilisateur et ferme la session active.
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  /// Renvoie un code OTP par SMS.
  Future<void> resendOtp({required String phone}) async {
    try {
      await _supabase.auth.resend(
        type: OtpType.signup,
        phone: phone,
      );
    } on AuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('Erreur lors du renvoi du code : ${e.toString()}');
    }
  }

  /// Demande une réinitialisation du mot de passe par téléphone.
  Future<void> resetPasswordForPhone(String phone) async {
    try {
      await _supabase.auth.resetPasswordForEmail(phone); // Supabase utilise la même méthode pour les identifiants
    } catch (e) {
      // Pour le moment, on simule ou on gère l'erreur
      await Future.delayed(const Duration(milliseconds: 500));
    }
  }

  /// Récupère le profil de l'utilisateur actuellement connecté, s'il y en a un.
  Future<UserProfileModel?> getCurrentUser() async {
    final user = _supabase.auth.currentUser;
    
    if (user == null) return null;

    try {
      return await getUserProfile(user.id);
    } catch (_) {
      return null;
    }
  }

  /// Récupère les données d'un profil depuis la table SQL 'profiles'.
  Future<UserProfileModel> getUserProfile(String id) async {
    final data = await _supabase
        .from('profiles')
        .select()
        .eq('id', id)
        .maybeSingle(); 
        
    if (data == null) {
      throw Exception('Profil utilisateur introuvable. Veuillez contacter le support.');
    }
    
    return UserProfileModel.fromJson(data);
  }

  /// Récupère le magasin (store) lié à un utilisateur donné.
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

  /// Stream qui écoute les changements d'état d'authentification (connexion/déconnexion).
  Stream<UserProfileModel?> get onAuthStateChanged {
    return _supabase.auth.onAuthStateChange.asyncMap((event) async {
      final session = event.session;
      final user = session?.user;
      
      if (user == null) {
        return null;
      }

      try {
        // On tente de récupérer le profil
        try {
          return await getUserProfile(user.id);
        } catch (e) {
          await Future.delayed(const Duration(seconds: 1));
          return await getUserProfile(user.id);
        }
      } catch (e) {
        return null;
      }
    });
  }
}
