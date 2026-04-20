import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/marketplace_article.dart';
import '../models/marketplace_order.dart';

abstract class MarketplaceRepository {
  Future<List<MarketplaceStore>> fetchStores();

  Future<List<MarketplaceArticle>> fetchArticles({required int storeId});

  Future<List<MarketplaceOrder>> fetchOrders({String? status, int? storeId});

  Future<MarketplaceOrder> submitOrder({
    required int storeId,
    required List<Map<String, dynamic>> items,
    String? memberNote,
  });
}

class MarketplaceRepositoryImpl implements MarketplaceRepository {
  MarketplaceRepositoryImpl({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  @override
  Future<List<MarketplaceStore>> fetchStores() async {
    final response = await _apiClient.get('/api/v1/marketplace/stores');
    final Object? payload = response.data;
    if (payload is! Map<String, dynamic>) {
      throw ApiException('Reponse serveur invalide.');
    }
    final Object? rows = payload['data'];
    if (rows is! List) return const <MarketplaceStore>[];
    return rows
        .whereType<Map<String, dynamic>>()
        .map(MarketplaceStore.fromJson)
        .toList(growable: false);
  }

  @override
  Future<List<MarketplaceArticle>> fetchArticles({required int storeId}) async {
    final response = await _apiClient.get(
      '/api/v1/marketplace/stores/$storeId/articles',
    );
    final Object? payload = response.data;
    if (payload is! Map<String, dynamic>) {
      throw ApiException('Reponse serveur invalide.');
    }
    final Object? rows = payload['data'];
    if (rows is! List) return const <MarketplaceArticle>[];
    return rows
        .whereType<Map<String, dynamic>>()
        .map(MarketplaceArticle.fromJson)
        .toList(growable: false);
  }

  @override
  Future<List<MarketplaceOrder>> fetchOrders({
    String? status,
    int? storeId,
  }) async {
    final Map<String, dynamic> query = <String, dynamic>{
      'per_page': 50,
      if (status != null && status.isNotEmpty) 'status': status,
      if (storeId != null) 'store_id': storeId,
    };

    final response = await _apiClient.get(
      '/api/v1/marketplace/orders',
      queryParameters: query,
    );
    final Object? payload = response.data;
    if (payload is! Map<String, dynamic>) {
      throw ApiException('Reponse serveur invalide.');
    }
    final Object? rows = payload['data'];
    if (rows is! List) return const <MarketplaceOrder>[];
    return rows
        .whereType<Map<String, dynamic>>()
        .map(MarketplaceOrder.fromJson)
        .toList(growable: false);
  }

  @override
  Future<MarketplaceOrder> submitOrder({
    required int storeId,
    required List<Map<String, dynamic>> items,
    String? memberNote,
  }) async {
    final response = await _apiClient.post(
      '/api/v1/marketplace/orders',
      data: <String, dynamic>{
        'store_id': storeId,
        'items': items,
        if (memberNote != null && memberNote.trim().isNotEmpty)
          'member_note': memberNote.trim(),
      },
    );
    final Object? payload = response.data;
    if (payload is! Map<String, dynamic>) {
      throw ApiException('Reponse serveur invalide apres commande.');
    }
    final Object? data = payload['data'];
    if (data is! Map<String, dynamic>) {
      throw ApiException('Donnees de commande introuvables.');
    }
    return MarketplaceOrder.fromJson(data);
  }
}
