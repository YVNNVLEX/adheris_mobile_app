import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/services/push_notification_service.dart';
import '../data/auth_repository.dart';
import '../models/authenticated_user.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (Ref ref) => AuthRepositoryImpl(),
);

final authViewModelProvider = StateNotifierProvider<AuthViewModel, AuthState>(
  (Ref ref) => AuthViewModel(ref.watch(authRepositoryProvider)),
);

class AuthState {
  const AuthState({
    this.isLoading = false,
    this.errorMessage,
    this.currentUser,
  });

  final bool isLoading;
  final String? errorMessage;
  final AuthenticatedUser? currentUser;

  AuthState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    AuthenticatedUser? currentUser,
    bool clearUser = false,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      currentUser: clearUser ? null : (currentUser ?? this.currentUser),
    );
  }
}

class AuthViewModel extends StateNotifier<AuthState> {
  AuthViewModel(this._repository) : super(const AuthState());

  final AuthRepository _repository;
  final PushNotificationService _push = PushNotificationService();

  bool get isAuthenticated => state.currentUser != null;

  Future<bool> login({
    required String email,
    required String password,
    bool remember = true,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final AuthenticatedUser user = await _repository.login(
        email: email,
        password: password,
        remember: remember,
      );
      state = state.copyWith(
        isLoading: false,
        currentUser: user,
        clearError: true,
      );
      return true;
    } on ApiException catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Impossible de se connecter pour le moment.',
      );
      return false;
    }
  }

  Future<bool> restoreSession() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final AuthenticatedUser? user = await _repository.getCurrentUser();
      if (user == null) {
        state = state.copyWith(
          isLoading: false,
          clearError: true,
          clearUser: true,
        );
        return false;
      }

      state = state.copyWith(
        isLoading: false,
        currentUser: user,
        clearError: true,
      );
      return true;
    } on ApiException catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: error.statusCode == 401 ? null : error.message,
        clearError: error.statusCode == 401,
        clearUser: true,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        clearError: true,
        clearUser: true,
      );
      return false;
    }
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true, clearError: true);

    // Best-effort: remove FCM token before session is invalidated.
    await _push.unregisterCurrentToken();

    try {
      await _repository.logout();
      state = state.copyWith(
        isLoading: false,
        clearError: true,
        clearUser: true,
      );
    } on ApiException catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: error.statusCode == 401 ? null : error.message,
        clearError: error.statusCode == 401,
        clearUser: true,
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        clearError: true,
        clearUser: true,
      );
    }
  }

  Future<void> refreshSessionSilently() async {
    if (state.currentUser == null) {
      return;
    }

    try {
      final AuthenticatedUser? user = await _repository.getCurrentUser();

      if (user == null) {
        state = state.copyWith(clearError: true, clearUser: true);
        return;
      }

      state = state.copyWith(currentUser: user, clearError: true);
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        state = state.copyWith(clearError: true, clearUser: true);
      }
    } catch (_) {
      // Keep the current in-memory state on transient failures.
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}
