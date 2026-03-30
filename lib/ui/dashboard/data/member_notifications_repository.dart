import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/member_notification.dart';

abstract class MemberNotificationsRepository {
  Future<MemberNotificationsPage> fetchNotifications({
    MemberNotificationFilter filter,
    int perPage,
    int page,
  });

  Future<int> fetchUnreadCount();

  Future<MemberNotification> markAsRead(String notificationId);

  Future<int> markAllAsRead();

  Future<void> deleteNotification(String notificationId);
}

class MemberNotificationsRepositoryImpl
    implements MemberNotificationsRepository {
  MemberNotificationsRepositoryImpl({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  @override
  Future<MemberNotificationsPage> fetchNotifications({
    MemberNotificationFilter filter = MemberNotificationFilter.all,
    int perPage = 50,
    int page = 1,
  }) async {
    final response = await _apiClient.get(
      '/api/v1/notifications',
      queryParameters: <String, dynamic>{
        'per_page': perPage,
        'page': page,
        if (filter.queryValue != null) 'status': filter.queryValue,
      },
    );

    final Object? payload = response.data;
    if (payload is! Map<String, dynamic>) {
      throw ApiException('Reponse serveur invalide pour les notifications.');
    }

    return MemberNotificationsPage.fromJson(payload);
  }

  @override
  Future<int> fetchUnreadCount() async {
    final MemberNotificationsPage page = await fetchNotifications(perPage: 1);
    return page.unreadCount;
  }

  @override
  Future<MemberNotification> markAsRead(String notificationId) async {
    final response = await _apiClient.post(
      '/api/v1/notifications/$notificationId/read',
    );

    final Object? payload = response.data;
    if (payload is! Map<String, dynamic>) {
      throw ApiException('Reponse serveur invalide pour la notification.');
    }

    final Object? data = payload['data'];
    if (data is! Map<String, dynamic>) {
      throw ApiException('Notification introuvable.');
    }

    return MemberNotification.fromJson(data);
  }

  @override
  Future<int> markAllAsRead() async {
    final response = await _apiClient.post('/api/v1/notifications/read-all');
    final Object? payload = response.data;
    if (payload is! Map<String, dynamic>) {
      throw ApiException('Reponse serveur invalide pour les notifications.');
    }

    final Object? summary = payload['summary'];
    if (summary is! Map<String, dynamic>) {
      throw ApiException('Resume des notifications introuvable.');
    }

    return _toInt(summary['marked_count']);
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    await _apiClient.delete('/api/v1/notifications/$notificationId');
  }
}

int _toInt(Object? value) {
  if (value is int) {
    return value;
  }

  if (value is String) {
    return int.tryParse(value) ?? 0;
  }

  return 0;
}
