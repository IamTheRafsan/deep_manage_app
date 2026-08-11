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
class SessionRefresher {
  SessionRefresher._();

  /// The refresh currently in flight, if any.
  ///
  /// A screen that fires five requests at once gets five 401s at once. Without
  /// this they would each start their own refresh, and four of them would be
  /// spending a refresh token that a fifth had already replaced. They all wait
  /// on the same call instead, and all retry with the one token it stores.
  static Future<bool>? _inFlight;

  /// Whether the session was renewed. Never throws — the caller's next move is
  /// either "retry" or "sign out", and both are decisions, not errors.
  static Future<bool> refresh() {
    return _inFlight ??= _performRefresh().whenComplete(() => _inFlight = null);
  }

  static Future<bool> _performRefresh() async {
    final prefs = await SharedPreferences.getInstance();
    final refreshToken = prefs.getString('refreshToken');

    // Sessions predating this feature have no stored refresh token. They get
    // the old behaviour — signed out at the end of the hour — once, and a
    // stored one from their next sign-in.
    if (refreshToken == null || refreshToken.isEmpty) {
      return false;
    }

    try {
      // A bare Dio on purpose: this one has no interceptors, so a 401 from the
      // refresh endpoint itself cannot come back round to trigger another
      // refresh. The recursion that guards against would be unbounded.
      final response = await Dio(
        BaseOptions(
          baseUrl: AppSetup.baseUrl,
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
          headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        ),
      ).post('/auth/refresh', data: {'refreshToken': refreshToken});

      final data = response.data;
      final accessToken = data is Map ? data['accessToken'] : null;
      if (accessToken is! String || accessToken.isEmpty) {
        return false;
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

      return true;
    } on DioException {
      // Expired, tampered with, or belonging to someone whose access has since
      // been withdrawn. All of them mean the same thing to the caller.
      return false;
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
