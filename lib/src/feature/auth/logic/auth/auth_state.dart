part of 'auth_cubit.dart';

enum AuthStatus { unknown, unauthenticated, authenticated }

@freezed
abstract class AuthState with _$AuthState {
  const AuthState._();

  const factory AuthState({
    @Default(AuthStatus.unknown) AuthStatus status,
    AuthUser? user,
    @Default(false) bool isSubmitting,

    /// Shown once on the Login screen (session expired, blocked …).
    String? message,
  }) = _AuthState;

  bool get isLoggedIn => status == AuthStatus.authenticated && user != null;
}
