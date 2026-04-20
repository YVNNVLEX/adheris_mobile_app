import 'package:dio/dio.dart';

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
    final Map<String, dynamic> payload = <String, dynamic>{
      'email': email,
      'password': password,
      'remember': remember,
    };

    Response<dynamic> response = await _apiClient.rawPost(
      '/api/v1/auth/login',
      data: payload,
    );

    if (response.statusCode == 200) {
      return _mapAuthenticatedUser(response.data);
    }

    // Laravel's guest middleware can redirect an already-authenticated session.
    // Clear the local cookies and retry once with the submitted credentials.
    if (response.statusCode == 302) {
      await _apiClient.clearSession();

      response = await _apiClient.rawPost('/api/v1/auth/login', data: payload);

      if (response.statusCode == 200) {
        return _mapAuthenticatedUser(response.data);
      }
    }

    throw ApiException(
      _resolveLoginMessage(response),
      statusCode: response.statusCode,
    );
  }

  Future<AuthenticatedUser?> getCurrentUser() async {
    final response = await _apiClient.rawGet('/api/v1/auth/me');

    if (response.statusCode == 200) {
      return _mapAuthenticatedUser(response.data);
    }

    if (response.statusCode == 401) {
      await _apiClient.clearSession();
      return null;
    }

    throw ApiException(
      'Impossible de verifier la session utilisateur.',
      statusCode: response.statusCode,
    );
  }

  Future<void> logout() async {
    try {
      final response = await _apiClient.rawPost('/api/v1/auth/logout');
      final int? statusCode = response.statusCode;

      if (statusCode == 204 || statusCode == 200 || statusCode == 401) {
        return;
      }

      throw ApiException(
        'Impossible de se deconnecter pour le moment.',
        statusCode: statusCode,
      );
    } finally {
      await _apiClient.clearSession();
    }
  }

  Future<void> updatePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    await _apiClient.post(
      '/api/v1/auth/password',
      data: <String, dynamic>{
        'current_password': currentPassword,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );
  }

  AuthenticatedUser _mapAuthenticatedUser(Object? payload) {
    if (payload is! Map<String, dynamic>) {
      throw ApiException('Reponse serveur invalide.');
    }

    final Object? data = payload['data'];
    if (data is! Map<String, dynamic>) {
      throw ApiException('Profil utilisateur introuvable dans la reponse.');
    }

    return AuthenticatedUser.fromJson(data);
  }

  String _resolveLoginMessage(Response<dynamic> response) {
    final Object? payload = response.data;

    if (payload is Map<String, dynamic>) {
      final Object? errors = payload['errors'];
      if (errors is Map<String, dynamic>) {
        for (final Object? field in errors.values) {
          if (field is List && field.isNotEmpty) {
            final String message = field.first.toString().trim();
            if (message.isNotEmpty) {
              return message;
            }
          }
        }
      }

      final String? message = payload['message']?.toString().trim();
      if (message != null && message.isNotEmpty) {
        return message;
      }
    }

    if (response.statusCode == 302) {
      return 'La session precedente n a pas ete fermee proprement. Reessayez.';
    }

    return 'Une erreur est survenue pendant la connexion.';
  }
}
