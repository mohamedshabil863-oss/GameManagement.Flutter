import 'package:management_app/import_bindings.dart';

part 'auth_state.dart';
part 'auth_cubit.freezed.dart';

/// Login, session restore and logout for all four roles.
///
/// The token is kept out of [AuthState] on purpose, so it never shows up in
/// state logs or `toString()`.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit({AuthRepo? repo, LoginThrottle? throttle})
      : _repo = repo ?? AuthRepo.instance,
        _throttle = throttle ?? LoginThrottle(),
        super(const AuthState());

  final AuthRepo _repo;
  final LoginThrottle _throttle;
  String? _token;

  /// Bearer token for API calls, null when logged out.
  String? get token => _token;

  Future<void> restore() async {
    try {
      final user = await _repo.me();
      _token = user == null ? null : await _repo.token();
      if (isClosed) return;
      emit(user == null
          ? const AuthState(status: AuthStatus.unauthenticated)
          : AuthState(status: AuthStatus.authenticated, user: user));
    } catch (e, s) {
      AppLogger.error(e, s, 'AuthCubit.restore');
      if (!isClosed) emit(const AuthState(status: AuthStatus.unauthenticated));
    }
  }

  /// Returns an error message, or null when the user is logged in.
  Future<String?> login({required String username, required String password}) async {
    final name = username.trim();
    if (name.isEmpty) return 'Enter your username';
    if (password.isEmpty) return 'Enter your password';
    if (_throttle.isLocked) {
      return 'Too many attempts. Try again in ${_throttle.remaining.inSeconds + 1} seconds.';
    }

    emit(state.copyWith(isSubmitting: true, message: null));
    try {
      final user = await _repo.login(username: name, password: password);
      _token = await _repo.token();
      _throttle.reset();
      if (!isClosed) emit(AuthState(status: AuthStatus.authenticated, user: user));
      return null;
    } on AuthException catch (e) {
      if (e.wrongCredentials) _throttle.recordFailure();
      if (!isClosed) emit(state.copyWith(isSubmitting: false));
      return e.message;
    } on AppException catch (e) {
      if (!isClosed) emit(state.copyWith(isSubmitting: false));
      return e.message;
    } catch (e, s) {
      AppLogger.error(e, s, 'AuthCubit.login');
      if (!isClosed) emit(state.copyWith(isSubmitting: false));
      return 'Could not connect. Check your internet and try again.';
    }
  }

  /// [message] explains the logout on the Login screen.
  Future<void> logout({String? message}) async {
    // The server call still needs the token; drop it afterwards.
    await _repo.logout();
    _token = null;
    if (!isClosed) emit(AuthState(status: AuthStatus.unauthenticated, message: message));
  }

  /// Returns an error message, or null on success. A changed password ends
  /// every session, so the user signs in again with the new one.
  Future<String?> changePassword({required String current, required String next}) async {
    try {
      await _repo.changePassword(current: current, next: next);
    } catch (e, s) {
      AppLogger.error(e, s);
      return AppException.messageOf(e);
    }
    await logout(message: 'Password changed. Please login with your new password.');
    return null;
  }

  Future<void> sessionExpired() async {
    if (_token == null) return;
    _token = null;
    await logout(message: 'Session expired. Please login again.');
  }

  Future<void> idleTimeout() => logout(message: 'Logged out after a period of inactivity.');

  /// Called when the app resumes: the account may have been blocked or
  /// changed meanwhile. A network error keeps the current session.
  Future<void> refreshSession() async {
    if (!state.isLoggedIn) return;
    try {
      final user = await _repo.me();
      if (isClosed) return;
      if (user == null) {
        await sessionExpired();
      } else {
        emit(state.copyWith(user: user));
      }
    } catch (e, s) {
      AppLogger.error(e, s, 'AuthCubit.refreshSession');
    }
  }

  void clearMessage() => emit(state.copyWith(message: null));

  @override
  void onChange(Change<AuthState> change) {
    super.onChange(change);
    if (change.currentState.user != change.nextState.user) {
      _applyScreenshotPolicy(change.nextState.user);
    }
  }

  void _applyScreenshotPolicy(AuthUser? user) {
    final allowed = user != null && (user.role == UserRole.master || user.can(UserPermission.screenshot));
    unawaited(allowed ? SecureScreen.allow() : SecureScreen.protect());
  }
}
