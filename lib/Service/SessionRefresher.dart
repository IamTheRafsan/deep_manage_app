import 'package:dio/dio.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'AppSetup.dart';

/// Trades the stored refresh token for a fresh access token.
///
/// Access tokens last an hour. Before this existed, that was also the length of
/// a session: the refresh token handed out at sign-in was parsed, discarded, and
/// never spent, so everyone was logged out on the hour — mid-sale, at the
/// counter, with a customer waiting.
/// How a refresh attempt ended.
enum RefreshResult {
  /// A new access token was stored.
  refreshed,

  /// The server refused it (expired, revoked) or there is no refresh token.
  rejected,

  /// The server could not be reached (offline, timeout). Says nothing about
  /// whether the session is still valid.
  unreachable,
}

class SessionRefresher {
  SessionRefresher._();

  /// The refresh currently in flight, if any.
  ///
  /// A screen that fires five requests at once gets five 401s at once. Without
  /// this they would each start their own refresh, and four of them would be
  /// spending a refresh token that a fifth had already replaced. They all wait
  /// on the same call instead, and all retry with the one token it stores.
  static Future<RefreshResult>? _inFlight;

  /// Clears any in-flight future left over from a previous app lifecycle.
  ///
  /// On Android, the Dart VM (and its static state) can survive between a
  /// backgrounded close and a warm reopen. If a refresh was in progress when
  /// the app was suspended, `_inFlight` may still point at a future that will
  /// never complete. Calling this at app startup prevents [refresh] from
  /// returning that stale handle and hanging the auth check indefinitely.
  static void resetOnStartup() {
    _inFlight = null;
  }

  /// Whether the session was renewed. Never throws — the caller's next move is
  /// either "retry" or "sign out", and both are decisions, not errors.
  static Future<bool> refresh() async =>
      (await refreshWithResult()) == RefreshResult.refreshed;

  /// Like [refresh], but tells "refused" apart from "could not reach the
  /// server", so an offline app start does not sign the user out.
  static Future<RefreshResult> refreshWithResult() {
    return _inFlight ??= _performRefresh().whenComplete(() => _inFlight = null);
  }

  static Future<RefreshResult> _performRefresh() async {
    final prefs = await SharedPreferences.getInstance();
    final refreshToken = prefs.getString('refreshToken');

    // Sessions predating this feature have no stored refresh token. They get
    // the old behaviour — signed out at the end of the hour — once, and a
    // stored one from their next sign-in.
    if (refreshToken == null || refreshToken.isEmpty) {
      return RefreshResult.rejected;
    }

    try {
      // A bare Dio on purpose: this one has no interceptors, so a 401 from the
      // refresh endpoint itself cannot come back round to trigger another
      // refresh. The recursion that guards against would be unbounded.
      //
      // The 20-second timeout here is intentionally shorter than the Dio
      // connect/receive timeouts. This is the startup auth check: if the server
      // doesn't answer within 20 s the user is better served by reaching the
      // login screen than by a frozen splash screen.
      final response = await Dio(
        BaseOptions(
          baseUrl: AppSetup.baseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        ),
      ).post('/auth/refresh', data: {'refreshToken': refreshToken})
          .timeout(const Duration(seconds: 20), onTimeout: () {
        throw DioException(
          requestOptions: RequestOptions(path: '/auth/refresh'),
          type: DioExceptionType.connectionTimeout,
        );
      });

      final data = response.data;
      final accessToken = data is Map ? data['accessToken'] : null;
      if (accessToken is! String || accessToken.isEmpty) {
        return RefreshResult.rejected;
      }

      await prefs.setString('token', accessToken);

      // The server rotates the refresh token, so storing the new one is what
      // makes the session slide: someone using the app daily is never signed
      // out. Dropping it here would cap every session at the refresh token's
      // own lifetime instead.
      final newRefreshToken = data is Map ? data['refreshToken'] : null;
      if (newRefreshToken is String && newRefreshToken.isNotEmpty) {
        await prefs.setString('refreshToken', newRefreshToken);
      }

      await _saveTenantIdFrom(accessToken, prefs);

      final userMap = data is Map ? data['user'] : null;
      if (userMap is Map && userMap['permissions'] is List) {
        final permissions = List<String>.from(userMap['permissions']);
        await prefs.setStringList('permissions', permissions);
      }

      return RefreshResult.refreshed;
    } on DioException catch (e) {
      // No response at all means the server was never reached (offline,
      // timeout): that says nothing about the session. Any response means the
      // server answered and refused it (expired, tampered with, or access
      // withdrawn).
      return e.response == null ? RefreshResult.unreachable : RefreshResult.rejected;
    } catch (_) {
      // TimeoutException from .timeout() if the DioException wrapping failed.
      return RefreshResult.unreachable;
    }
  }

  /// Keeps the stored tenant id in step with the new token.
  ///
  /// Same business every time in practice, but the tenant is read from prefs by
  /// screens and from the token by the server. Letting the two drift is the kind
  /// of bug that shows up as one shop seeing another's data.
  static Future<void> _saveTenantIdFrom(
      String accessToken, SharedPreferences prefs) async {
    try {
      final tenantId = JwtDecoder.decode(accessToken)['tenantId'];
      if (tenantId != null) {
        await prefs.setString('tenantId', tenantId.toString());
      }
    } catch (_) {
      // Non-critical: the token itself still carries the tenant.
    }
  }
}
