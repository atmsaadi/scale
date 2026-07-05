import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_state.dart';
import 'auth_providers.dart';

/// --------------------------------------------------------------------------
/// [AuthNotifier] gère l'état global de l'authentification.
/// Il surveille si l'utilisateur est connecté, déconnecté ou s'il y a une erreur.
/// --------------------------------------------------------------------------
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;
  StreamSubscription? _subscription;

  AuthNotifier(this._repository) : super(const AuthInitial()) {
    _init();
  }

  /// Initialisation du notifier au démarrage.
  Future<void> _init() async {
    try {
      // 1. On vérifie si une session utilisateur existe déjà localement
      final currentUser = await _repository.getCurrentUser();
      if (currentUser != null) {
        state = Authenticated(currentUser);
      } else {
        state = const Unauthenticated();
      }
    } catch (_) {
      state = const Unauthenticated();
    }

    // 2. On s'abonne aux changements d'état en temps réel (via Supabase)
    // Cela permet de réagir instantanément si la session expire ou si
    // l'utilisateur se déconnecte depuis un autre endroit.
    _subscription = _repository.onAuthStateChanged.listen(
      (user) {
        if (user != null) {
          // Si on reçoit un utilisateur valide (confirmé), on passe en Authenticated
          // même si on était en attente d'OTP.
          state = Authenticated(user);
        } else {
          // On ne repasse en Unauthenticated QUE si l'utilisateur était connecté auparavant.
          // Cela évite que les états intermédiaires de chargement, de besoin de vérification (OTP)
          // ou d'erreur ne soient écrasés par un signal asynchrone 'null' de Supabase (ex: après signOut lors de l'inscription).
          if (state is Authenticated) {
            state = const Unauthenticated();
          }
        }
      },
      onError: (err) {
        state = AuthError(err.toString());
      },
    );
  }

  /// Permet d'obtenir l'état actuel de l'authentification.
  AuthState get currentState => state;

  /// Permet de forcer manuellement un changement d'état (ex: passer à AuthLoading).
  void updateState(AuthState newState) {
    state = newState;
  }

  @override
  void dispose() {
    // Toujours annuler l'abonnement quand le notifier est détruit pour éviter les fuites de mémoire.
    _subscription?.cancel();
    super.dispose();
  }
}

/// Provider qui expose l'état de l'authentification à toute l'application.
final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthNotifier(repository);
});
