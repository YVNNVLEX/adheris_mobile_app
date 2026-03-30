import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/member_profile.dart';

abstract class MemberProfileRepository {
  Future<MemberProfile> fetchProfile({required int adherentId});

  Future<MemberProfile> updateProfile({
    required int adherentId,
    required Map<String, dynamic> payload,
  });
}

class MemberProfileRepositoryImpl implements MemberProfileRepository {
  MemberProfileRepositoryImpl({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  @override
  Future<MemberProfile> fetchProfile({required int adherentId}) async {
    final response = await _apiClient.get('/api/v1/adherents/$adherentId');
    return _mapProfileResponse(
      response.data,
      fallbackMessage: 'Profil adherent introuvable.',
    );
  }

  @override
  Future<MemberProfile> updateProfile({
    required int adherentId,
    required Map<String, dynamic> payload,
  }) async {
    final response = await _apiClient.patch(
      '/api/v1/adherents/$adherentId',
      data: payload,
    );

    return _mapProfileResponse(
      response.data,
      fallbackMessage: 'Reponse serveur invalide apres mise a jour.',
    );
  }

  MemberProfile _mapProfileResponse(
    Object? payload, {
    required String fallbackMessage,
  }) {
    if (payload is! Map<String, dynamic>) {
      throw ApiException('Reponse serveur invalide pour le profil adherent.');
    }

    final Object? data = payload['data'];
    if (data is! Map<String, dynamic>) {
      throw ApiException(fallbackMessage);
    }

    try {
      return MemberProfile.fromJson(data);
    } on FormatException catch (_) {
      throw ApiException('Donnees adherent invalides.');
    }
  }
}
