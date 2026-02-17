import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/auth_service.dart';
import '../../models/user_model.dart';

/// ------------------
/// Auth State
/// ------------------
class AuthState {
  final User? user;
  final bool isLoading;
  final String? error;

  AuthState({
    this.user,
    this.isLoading = false,
    this.error,
  });

  AuthState copyWith({
    User? user,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }

  bool get isAuthenticated => user != null;
}

/// ------------------
/// Auth Notifier
/// ------------------
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService;

  AuthNotifier(this._authService) : super(AuthState(isLoading: true)) {
    _init();
  }

  /// Initialize auth state on app start
  Future<void> _init() async {
    try {
      final loggedIn = await _authService.isLoggedIn();
      if (loggedIn) {
        final id = await _authService.getUserId() ?? '';
        final email = await _authService.getUserEmail() ?? '';
        final name = await _authService.getUserName() ?? email.split('@')[0];
        state = AuthState(user: User(id: id, email: email, name: name));
      } else {
        state = AuthState();
      }
    } catch (e) {
      state = AuthState(error: e.toString());
    }
  }

  /// ------------------
  /// Sign Up
  /// ------------------
  Future<void> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _authService.signUp(email: email, password: password, name: name);
      final id = await _authService.getUserId() ?? '';
      state = state.copyWith(user: User(id: id, email: email, name: name));
    } catch (e) {
      state = state.copyWith(error: e.toString());
      rethrow;
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  /// ------------------
  /// Sign In
  /// ------------------
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _authService.signIn(email: email, password: password);
      final id = await _authService.getUserId() ?? '';
      final name = await _authService.getUserName() ?? email.split('@')[0];
      state = state.copyWith(user: User(id: id, email: email, name: name));
    } catch (e) {
      state = state.copyWith(error: e.toString());
      rethrow;
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  /// ------------------
  /// Sign Out
  /// ------------------
  Future<void> signOut() async {
    await _authService.signOut();
    state = state.copyWith(user: null);
  }

  /// ------------------
  /// Update Profile
  /// ------------------
  Future<void> updateProfile({String? name}) async {
    if (name == null) return;
    await _authService.updateProfile(name: name);
    if (state.user != null) {
      state = state.copyWith(
        user: User(
          id: state.user!.id,
          email: state.user!.email,
          name: name,
        ),
      );
    }
  }
}

/// ------------------
/// Providers
/// ------------------
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService.instance;
});

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authService = ref.watch(authServiceProvider);
  return AuthNotifier(authService);
});
