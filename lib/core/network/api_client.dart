import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';

import '../config/app_config.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient._internal()
    : _dio = Dio(
        BaseOptions(
          baseUrl: AppConfig.apiBaseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          responseType: ResponseType.json,
          headers: <String, String>{'Accept': 'application/json'},
        ),
      ) {
    _dio.interceptors.add(CookieManager(_cookieJar));
  }

  static final ApiClient _instance = ApiClient._internal();

  factory ApiClient() => _instance;

  final Dio _dio;
  final CookieJar _cookieJar = CookieJar();

  Future<Response<dynamic>> post(
    String path, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.post<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
      );
    } on DioException catch (error) {
      throw ApiException(_buildErrorMessage(error));
    } catch (_) {
      throw ApiException(
        'Une erreur inattendue est survenue. Veuillez reessayer.',
      );
    }
  }

  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.get<dynamic>(path, queryParameters: queryParameters);
    } on DioException catch (error) {
      throw ApiException(_buildErrorMessage(error));
    } catch (_) {
      throw ApiException(
        'Une erreur inattendue est survenue. Veuillez reessayer.',
      );
    }
  }

  String _buildErrorMessage(DioException error) {
    final Object? payload = error.response?.data;
    if (payload is Map<String, dynamic>) {
      final String? topLevelMessage = payload['message']?.toString();
      final Object? rawErrors = payload['errors'];

      if (rawErrors is Map<String, dynamic>) {
        for (final Object? fieldValue in rawErrors.values) {
          if (fieldValue is List && fieldValue.isNotEmpty) {
            final String message = fieldValue.first.toString().trim();
            if (message.isNotEmpty) {
              return message;
            }
          }
        }
      }

      if (topLevelMessage != null && topLevelMessage.trim().isNotEmpty) {
        return topLevelMessage.trim();
      }
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return 'Impossible de contacter le serveur. Verifiez votre connexion.';
    }

    return 'Une erreur est survenue pendant la requete.';
  }
}
