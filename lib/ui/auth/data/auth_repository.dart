import '../models/authenticated_user.dart';
import 'auth_remote_data_source.dart';

abstract class AuthRepository {
  Future<AuthenticatedUser> login({
    required String email,
    required String password,
    bool remember,
  });

  Future<AuthenticatedUser?> getCurrentUser();

  Future<void> logout();

  Future<void> updatePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  });
}

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({AuthRemoteDataSource? remoteDataSource})
    : _remoteDataSource = remoteDataSource ?? AuthRemoteDataSource();

  final AuthRemoteDataSource _remoteDataSource;

  @override
  Future<AuthenticatedUser> login({
    required String email,
    required String password,
    bool remember = true,
  }) {
    return _remoteDataSource.login(
      email: email,
      password: password,
      remember: remember,
    );
  }

  @override
  Future<AuthenticatedUser?> getCurrentUser() {
    return _remoteDataSource.getCurrentUser();
  }

  @override
  Future<void> logout() {
    return _remoteDataSource.logout();
  }

  @override
  Future<void> updatePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) {
    return _remoteDataSource.updatePassword(
      currentPassword: currentPassword,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
  }
}
