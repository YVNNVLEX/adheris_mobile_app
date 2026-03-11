import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/authenticated_user.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<AuthenticatedUser> login({
    required String email,
    required String password,
    bool remember = true,
  }) async {
    final response = await _apiClient.post(
      '/api/v1/auth/login',
      data: <String, dynamic>{
        'email': email,
        'password': password,
        'remember': remember,
      },
    );

    final Object? payload = response.data;
    if (payload is! Map<String, dynamic>) {
      throw ApiException('Reponse serveur invalide.');
    }

    final Object? data = payload['data'];
    if (data is! Map<String, dynamic>) {
      throw ApiException('Profil utilisateur introuvable dans la reponse.');
    }

    return AuthenticatedUser.fromJson(data);
  }
}
