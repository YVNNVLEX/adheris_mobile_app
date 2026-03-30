import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/user_transaction.dart';

abstract class UserTransactionsRepository {
  Future<List<UserTransaction>> fetchTransactions({
    required int adherentId,
    int perPage,
    String? operationType,
  });
}

class UserTransactionsRepositoryImpl implements UserTransactionsRepository {
  UserTransactionsRepositoryImpl({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  @override
  Future<List<UserTransaction>> fetchTransactions({
    required int adherentId,
    int perPage = 5,
    String? operationType,
  }) async {
    final response = await _apiClient.get(
      '/api/v1/treasury/operations',
      queryParameters: <String, dynamic>{
        'adherent_id': adherentId,
        'per_page': perPage,
        if (operationType != null && operationType.trim().isNotEmpty)
          'operation_type': operationType,
      },
    );

    final Object? payload = response.data;
    if (payload is! Map<String, dynamic>) {
      throw ApiException('Reponse serveur invalide pour les transactions.');
    }

    final Object? rows = payload['data'];
    if (rows is! List) {
      throw ApiException('Liste des transactions introuvable.');
    }

    return rows
        .whereType<Map<String, dynamic>>()
        .map(UserTransaction.fromJson)
        .toList(growable: false);
  }
}
