import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/dashboard_summary.dart';

abstract class DashboardSummaryRepository {
  Future<DashboardSummary> fetchSummary();
}

class DashboardSummaryRepositoryImpl implements DashboardSummaryRepository {
  DashboardSummaryRepositoryImpl({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  @override
  Future<DashboardSummary> fetchSummary() async {
    final response = await _apiClient.get('/api/v1/dashboard/summary');
    final Object? payload = response.data;

    if (payload is! Map<String, dynamic>) {
      throw ApiException('Reponse serveur invalide pour le dashboard.');
    }

    final Object? data = payload['data'];
    if (data is! Map<String, dynamic>) {
      throw ApiException('Synthese dashboard introuvable.');
    }

    try {
      return DashboardSummary.fromJson(data);
    } on FormatException catch (_) {
      throw ApiException('Donnees dashboard invalides.');
    }
  }
}
