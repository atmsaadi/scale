import '../../domain/entities/user_profile.dart';

abstract class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class Authenticated extends AuthState {
  final UserProfile user;

  const Authenticated(this.user);
}

class Unauthenticated extends AuthState {
  const Unauthenticated();
}

class AuthNeedsVerification extends AuthState {
  final String phone;
  
  const AuthNeedsVerification(this.phone);
}

class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);
}
