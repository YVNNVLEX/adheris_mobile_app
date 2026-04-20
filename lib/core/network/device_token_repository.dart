import 'api_client.dart';
import 'api_exception.dart';

abstract class DeviceTokenRepository {
  Future<void> register({required String token, required String platform});
  Future<void> unregister({required String token});
}

class DeviceTokenRepositoryImpl implements DeviceTokenRepository {
  DeviceTokenRepositoryImpl({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  @override
  Future<void> register({
    required String token,
    required String platform,
  }) async {
    try {
      await _apiClient.post(
        '/api/v1/device-tokens',
        data: {'token': token, 'platform': platform},
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      // Silently ignore — push is best-effort.
    }
  }

  @override
  Future<void> unregister({required String token}) async {
    try {
      await _apiClient.delete(
        '/api/v1/device-tokens',
        data: {'token': token},
      );
    } catch (_) {
      // Silently ignore.
    }
  }
}
