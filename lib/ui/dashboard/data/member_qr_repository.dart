import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/member_permanent_qr.dart';

abstract class MemberQrRepository {
  Future<MemberPermanentQr> fetchPermanentQr({required int adherentId});
}

class MemberQrRepositoryImpl implements MemberQrRepository {
  MemberQrRepositoryImpl({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  @override
  Future<MemberPermanentQr> fetchPermanentQr({required int adherentId}) async {
    final response = await _apiClient.get(
      '/api/v1/adherents/$adherentId/permanent-meeting-qr',
    );

    final Object? payload = response.data;
    if (payload is! Map<String, dynamic>) {
      throw ApiException('Reponse serveur invalide pour le QR adherent.');
    }

    final Object? data = payload['data'];
    if (data is! Map<String, dynamic>) {
      throw ApiException('QR adherent introuvable.');
    }

    return MemberPermanentQr.fromJson(data);
  }
}
