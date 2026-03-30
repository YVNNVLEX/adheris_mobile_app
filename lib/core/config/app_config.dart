import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  const AppConfig._();

  // Fallback LAN host if no device-specific URL is configured in `.env`.
  static const String localNetworkHost = '192.168.1.3';
  static const int apiPort = 8000;

  static const String _apiBaseUrlOverride = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static String _apiBaseUrl = '';
  static String _emulatorBaseUrl = 'http://10.0.2.2:$apiPort';
  static String _physicalDeviceBaseUrl = '';
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    await _loadDotEnv();
    _emulatorBaseUrl =
        _readConfiguredUrl('API_BASE_URL_EMULATOR') ??
        _readConfiguredUrl('URL_DEVICE_API') ??
        'http://10.0.2.2:$apiPort';
    _physicalDeviceBaseUrl =
        _readConfiguredUrl('API_BASE_URL_DEVICE') ??
        _readConfiguredUrl('URL_VIRTUAL') ??
        _buildLanUrl();

    final String override = _apiBaseUrlOverride.trim();
    if (override.isNotEmpty) {
      _apiBaseUrl = override;
      _initialized = true;
      return;
    }

    _apiBaseUrl = await _resolveAutoBaseUrl();
    _initialized = true;
  }

  static String get apiBaseUrl {
    if (_apiBaseUrl.isNotEmpty) {
      return _apiBaseUrl;
    }

    return _physicalDeviceBaseUrl.isNotEmpty
        ? _physicalDeviceBaseUrl
        : _buildLanUrl();
  }

  static Future<void> _loadDotEnv() async {
    if (dotenv.isInitialized) {
      return;
    }

    try {
      await dotenv.load(fileName: '.env');
    } catch (_) {
      // Keep silent: config falls back to hardcoded local defaults.
    }
  }

  static String? _readConfiguredUrl(String key) {
    if (!dotenv.isInitialized) {
      return null;
    }

    final String value = dotenv.env[key]?.trim() ?? '';
    if (value.isEmpty) {
      return null;
    }

    return value.replaceAll('"', '');
  }

  static Future<String> _resolveAutoBaseUrl() async {
    if (kIsWeb) {
      return _physicalDeviceBaseUrl;
    }

    final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

    try {
      switch (defaultTargetPlatform) {
        case TargetPlatform.android:
          final AndroidDeviceInfo info = await deviceInfo.androidInfo;
          return info.isPhysicalDevice
              ? _physicalDeviceBaseUrl
              : _emulatorBaseUrl;
        case TargetPlatform.iOS:
          final IosDeviceInfo info = await deviceInfo.iosInfo;
          if (info.isPhysicalDevice) {
            return _physicalDeviceBaseUrl;
          }

          return _readConfiguredUrl('API_BASE_URL_IOS_SIMULATOR') ??
              'http://127.0.0.1:$apiPort';
        default:
          return _physicalDeviceBaseUrl;
      }
    } catch (_) {
      return _physicalDeviceBaseUrl;
    }
  }

  static String _buildLanUrl() => 'http://$localNetworkHost:$apiPort';
}
