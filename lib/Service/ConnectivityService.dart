import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// Service for monitoring device network connectivity (WiFi / Mobile Data).
class ConnectivityService {
  static final Connectivity _connectivity = Connectivity();
  static final StreamController<bool> _controller =
      StreamController<bool>.broadcast();

  static Stream<bool> get onConnectivityChanged => _controller.stream;
  static bool _lastKnownStatus = true;
  static bool get isCurrentlyOnline => _lastKnownStatus;

  static void initialize() {
    _connectivity.onConnectivityChanged.listen((results) {
      final isOnline = _hasConnection(results);
      if (isOnline != _lastKnownStatus) {
        _lastKnownStatus = isOnline;
        _controller.add(isOnline);
        if (kDebugMode) {
          print('[ConnectivityService] Connection changed: isOnline = $isOnline');
        }
      }
    });

    // Initial check
    checkConnectivity();
  }

  static Future<bool> checkConnectivity() async {
    try {
      final results = await _connectivity.checkConnectivity();
      final isOnline = _hasConnection(results);
      _lastKnownStatus = isOnline;
      return isOnline;
    } catch (e) {
      if (kDebugMode) print('[ConnectivityService] check error: $e');
      return true;
    }
  }

  static bool _hasConnection(List<ConnectivityResult> results) {
    if (results.isEmpty) return false;
    return results.any((r) =>
        r == ConnectivityResult.wifi ||
        r == ConnectivityResult.mobile ||
        r == ConnectivityResult.ethernet);
  }
}
