import 'dart:io';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:path_provider/path_provider.dart';

import '../config/app_config.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient._internal();

  static final ApiClient _instance = ApiClient._internal();

  factory ApiClient() => _instance;

  late final Dio _dio;
  late final PersistCookieJar _cookieJar;
  bool _initialized = false;

  static Future<void> initialize() => _instance._initialize();

  Future<void> _initialize() async {
    if (_initialized) {
      return;
    }

    final Directory appDirectory = await getApplicationDocumentsDirectory();
    final String cookieDirectory =
        '${appDirectory.path}${Platform.pathSeparator}cookies';

    _cookieJar = PersistCookieJar(
      ignoreExpires: true,
      storage: FileStorage(cookieDirectory),
    );

    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        responseType: ResponseType.json,
        headers: <String, String>{'Accept': 'application/json'},
      ),
    );
    _dio.interceptors.add(CookieManager(_cookieJar));

    _initialized = true;
  }

  Future<void> _ensureInitialized() async {
    if (_initialized) {
      return;
    }

    await _initialize();
  }

  Future<Response<dynamic>> post(
    String path, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      await _ensureInitialized();

      final Response<dynamic> response = await _dio.post<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
      );

      _throwIfErrorStatus(response);
      return response;
    } on DioException catch (error) {
      throw _buildApiException(error);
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
      await _ensureInitialized();

      final Response<dynamic> response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
      );

      _throwIfErrorStatus(response);
      return response;
    } on DioException catch (error) {
      throw _buildApiException(error);
    } catch (_) {
      throw ApiException(
        'Une erreur inattendue est survenue. Veuillez reessayer.',
      );
    }
  }

  Future<Response<dynamic>> delete(
    String path, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      await _ensureInitialized();

      final Response<dynamic> response = await _dio.delete<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
      );

      _throwIfErrorStatus(response);
      return response;
    } on DioException catch (error) {
      throw _buildApiException(error);
    } catch (_) {
      throw ApiException(
        'Une erreur inattendue est survenue. Veuillez reessayer.',
      );
    }
  }

  Future<Response<dynamic>> patch(
    String path, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      await _ensureInitialized();

      final Response<dynamic> response = await _dio.patch<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
      );

      _throwIfErrorStatus(response);
      return response;
    } on DioException catch (error) {
      throw _buildApiException(error);
    } catch (_) {
      throw ApiException(
        'Une erreur inattendue est survenue. Veuillez reessayer.',
      );
    }
  }

  Future<Response<dynamic>> rawPost(
    String path, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      await _ensureInitialized();

      return await _dio.post<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(validateStatus: (_) => true),
      );
    } on DioException catch (error) {
      throw _buildApiException(error);
    } catch (_) {
      throw ApiException(
        'Une erreur inattendue est survenue. Veuillez reessayer.',
      );
    }
  }

  Future<Response<dynamic>> rawGet(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      await _ensureInitialized();

      return await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
        options: Options(validateStatus: (_) => true),
      );
    } on DioException catch (error) {
      throw _buildApiException(error);
    } catch (_) {
      throw ApiException(
        'Une erreur inattendue est survenue. Veuillez reessayer.',
      );
    }
  }

  Future<String> downloadFile(
    String path, {
    String? fileName,
    String subdirectory = 'downloads',
  }) async {
    try {
      await _ensureInitialized();

      final Directory appDirectory = await getApplicationDocumentsDirectory();
      final String safeSubdirectory = _sanitizeFileComponent(subdirectory);
      final Directory targetDirectory = Directory(
        safeSubdirectory.isEmpty
            ? appDirectory.path
            : '${appDirectory.path}${Platform.pathSeparator}$safeSubdirectory',
      );

      if (!targetDirectory.existsSync()) {
        targetDirectory.createSync(recursive: true);
      }

      final String resolvedFileName = _sanitizeFileComponent(
        fileName ?? _extractFileName(path),
      );
      final String fallbackFileName = resolvedFileName.isNotEmpty
          ? resolvedFileName
          : 'telechargement-${DateTime.now().millisecondsSinceEpoch}.bin';
      final String targetPath =
          '${targetDirectory.path}${Platform.pathSeparator}$fallbackFileName';

      await _dio.download(
        path,
        targetPath,
        options: Options(responseType: ResponseType.bytes),
        deleteOnError: true,
      );

      return targetPath;
    } on DioException catch (error) {
      throw _buildApiException(error);
    } catch (_) {
      throw ApiException(
        'Une erreur inattendue est survenue. Veuillez reessayer.',
      );
    }
  }

  Future<void> clearSession() async {
    await _ensureInitialized();
    await _cookieJar.deleteAll();
  }

  void _throwIfErrorStatus(Response<dynamic> response) {
    final int? statusCode = response.statusCode;
    if (statusCode != null && statusCode >= 400) {
      throw ApiException(
        _extractResponseMessage(response.data),
        statusCode: statusCode,
      );
    }
  }

  ApiException _buildApiException(DioException error) {
    final Response<dynamic>? response = error.response;
    if (response != null) {
      return ApiException(
        _extractResponseMessage(response.data),
        statusCode: response.statusCode,
      );
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return ApiException(
        'Impossible de contacter le serveur. Verifiez votre connexion.',
      );
    }

    return ApiException('Une erreur est survenue pendant la requete.');
  }

  String _extractResponseMessage(Object? payload) {
    if (payload is Map<String, dynamic>) {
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

      final String? message = payload['message']?.toString().trim();
      if (message != null && message.isNotEmpty) {
        return message;
      }
    }

    return 'Une erreur est survenue pendant la requete.';
  }

  String _extractFileName(String path) {
    final Uri? uri = Uri.tryParse(path);
    if (uri != null && uri.pathSegments.isNotEmpty) {
      return uri.pathSegments.last;
    }

    final List<String> segments = path.split(RegExp(r'[\\/]'));
    return segments.isNotEmpty ? segments.last : '';
  }

  String _sanitizeFileComponent(String value) {
    return value.replaceAll(RegExp(r'[<>:"/\\|?*]'), '_').trim();
  }
}
