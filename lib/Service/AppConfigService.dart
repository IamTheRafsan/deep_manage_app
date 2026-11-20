import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Fetches remotely-configurable app settings from the backend.
/// Results are cached in SharedPreferences so the app works offline.
class AppConfigService {
  static const String _prefKeyVideoUrl = 'training_video_url_cached';
  static const String _fallbackVideoUrl = 'https://youtu.be/vL9MGKMpIX0';

  static AppConfigService? _instance;
  static AppConfigService get instance => _instance ??= AppConfigService._();
  AppConfigService._();

  /// Returns the training video URL.
  /// Tries the backend first, falls back to the local cache, then to the
  /// hard-coded default if both fail (e.g. first run with no connectivity).
  Future<String> getTrainingVideoUrl({required String baseUrl}) async {
    try {
      final dio = Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 8),
      ));
      final res = await dio.get('$baseUrl/app-config/training-video-url');
      final url = (res.data as Map<String, dynamic>)['url'] as String? ??
          _fallbackVideoUrl;
      // Cache for future offline use.
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKeyVideoUrl, url);
      return url;
    } catch (_) {
      // Network unavailable — try the cached value.
      try {
        final prefs = await SharedPreferences.getInstance();
        return prefs.getString(_prefKeyVideoUrl) ?? _fallbackVideoUrl;
      } catch (_) {
        return _fallbackVideoUrl;
      }
    }
  }
}

