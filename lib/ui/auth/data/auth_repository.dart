import '../models/authenticated_user.dart';
import 'auth_remote_data_source.dart';

abstract class AuthRepository {
  Future<AuthenticatedUser> login({
    required String email,
    required String password,
    bool remember,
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
}
