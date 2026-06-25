import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_state.dart';
import '../../../../app/providers.dart';

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;
  StreamSubscription? _subscription;

  AuthNotifier(this._repository) : super(const AuthInitial()) {
    _init();
  }

  Future<void> _init() async {
    try {
      final currentUser = await _repository.getCurrentUser();
      if (currentUser != null) {
        state = Authenticated(currentUser);
      } else {
        state = const Unauthenticated();
      }
    } catch (_) {
      state = const Unauthenticated();
    }

    // Subscribe to state changes from Supabase
    _subscription = _repository.onAuthStateChanged.listen(
      (user) {
        if (user != null) {
          state = Authenticated(user);
        } else {
          state = const Unauthenticated();
        }
      },
      onError: (err) {
        state = AuthError(err.toString());
      },
    );
  }

  void updateState(AuthState newState) {
    state = newState;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

// Provider for AuthNotifier
final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthNotifier(repository);
});
