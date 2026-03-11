import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

class AppConfig {
  const AppConfig._();

  // Update this when your PC IP changes on the local network.
  static const String localNetworkHost = '10.118.166.74';
  static const int apiPort = 8000;

  static const String _apiBaseUrlOverride = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static String _apiBaseUrl = '';
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) {
      return;
    }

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

    return _buildLanUrl();
  }

  static Future<String> _resolveAutoBaseUrl() async {
    if (kIsWeb) {
      return _buildLanUrl();
    }

    final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

    try {
      switch (defaultTargetPlatform) {
        case TargetPlatform.android:
          final AndroidDeviceInfo info = await deviceInfo.androidInfo;
          if (info.isPhysicalDevice) {
            return _buildLanUrl();
          }
          return 'http://10.0.2.2:$apiPort';
        case TargetPlatform.iOS:
          final IosDeviceInfo info = await deviceInfo.iosInfo;
          if (info.isPhysicalDevice) {
            return _buildLanUrl();
          }
          return 'http://127.0.0.1:$apiPort';
        default:
          return _buildLanUrl();
      }
    } catch (_) {
      return _buildLanUrl();
    }
  }

  static String _buildLanUrl() => 'http://$localNetworkHost:$apiPort';
}
