import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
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

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}
