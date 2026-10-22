import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Service for monitoring device network connectivity (WiFi / Mobile Data / Internet).
class ConnectivityService {
  static final Connectivity _connectivity = Connectivity();
  static final StreamController<bool> _controller =
      StreamController<bool>.broadcast();

  static Stream<bool> get onConnectivityChanged => _controller.stream;
  static bool _lastKnownStatus = true;
  static bool get isCurrentlyOnline => _lastKnownStatus;

  static void initialize() {
    _connectivity.onConnectivityChanged.listen((results) async {
      final hasRadio = _hasConnection(results);
      if (!hasRadio) {
        setOnline(false);
      } else {
        final isReallyOnline = await checkInternetReachability();
        setOnline(isReallyOnline);
      }
    });

    // Initial check
    checkConnectivity();
  }

  /// Explicitly update the online state (e.g., when an API request fails with a connection error)
  static void setOnline(bool isOnline) {
    if (_lastKnownStatus != isOnline) {
      _lastKnownStatus = isOnline;
      _controller.add(isOnline);
      if (kDebugMode) {
        print('[ConnectivityService] Connection changed: isOnline = $isOnline');
      }
    }
  }

  static Future<bool> Function()? checkConnectivityOverride;

  /// Checks connectivity via radio interfaces and DNS reachability.
  static Future<bool> checkConnectivity() async {
    if (checkConnectivityOverride != null) {
      final isOnline = await checkConnectivityOverride!();
      setOnline(isOnline);
      return isOnline;
    }
    try {
      final results = await _connectivity.checkConnectivity();
      final hasRadio = _hasConnection(results);
      if (!hasRadio) {
        setOnline(false);
        return false;
      }

      final isOnline = await checkInternetReachability();
      setOnline(isOnline);
      return isOnline;
    } catch (e) {
      if (kDebugMode) print('[ConnectivityService] check error: $e');
      return _lastKnownStatus;
    }
  }

  /// Checks if real internet (DNS resolution / HTTP endpoint) is reachable.
  static Future<bool> checkInternetReachability() async {
    try {
      if (kIsWeb) return true;

      // Check external DNS host
      final result = await InternetAddress.lookup('dns.google')
          .timeout(const Duration(seconds: 4));
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      // If DNS lookup fails, try cloudflare
      try {
        final fallback = await InternetAddress.lookup('one.one.one.one')
            .timeout(const Duration(seconds: 4));
        return fallback.isNotEmpty && fallback[0].rawAddress.isNotEmpty;
      } catch (_) {
        return false;
      }
    }
  }

  static bool _hasConnection(List<ConnectivityResult> results) {
    if (results.isEmpty) return false;
    return results.any((r) =>
        r == ConnectivityResult.wifi ||
        r == ConnectivityResult.mobile ||
        r == ConnectivityResult.ethernet);
  }

  /// Helper to determine if an exception was caused by a network connection failure.
  static bool isConnectionError(dynamic error) {
    if (error == null) return false;

    if (error is DioException) {
      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        return true;
      }
      final inner = error.error;
      if (inner is SocketException) return true;
      final msg = error.message?.toLowerCase() ?? '';
      if (msg.contains('socketexception') ||
          msg.contains('network is unreachable') ||
          msg.contains('failed host lookup') ||
          msg.contains('connection refused') ||
          msg.contains('connection reset') ||
          msg.contains('connection closed') ||
          msg.contains('no address associated with hostname') ||
          msg.contains('software caused connection abort')) {
        return true;
      }
    }

    if (error is SocketException) return true;
    if (error is TimeoutException) return true;

    final str = error.toString().toLowerCase();
    if (str.contains('no_internet') ||
        str.contains('socketexception') ||
        str.contains('network is unreachable') ||
        str.contains('failed host lookup') ||
        str.contains('connection refused') ||
        str.contains('connection error') ||
        str.contains('clientexception') ||
        str.contains('os error: network is unreachable')) {
      return true;
    }

    return false;
  }
}
