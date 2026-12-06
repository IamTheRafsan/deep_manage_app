import 'package:dio/dio.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Model/LoginModel/AuthResponse.dart';
import '../Model/LoginModel/LoginRequest.dart';
import '../Model/LoginModel/RegisterRequest.dart';
import '../Model/User/UserModel.dart';
import '../Service/ConnectivityService.dart';
import '../Service/SessionRefresher.dart';

class AuthRepository {
  final Dio _dio;

  AuthRepository(this._dio);

  // ── Login ───────────────────────────────────────────────────────────────────

  /// Calls `POST /auth/login`, which returns a token already scoped to this
  /// account's business.
  Future<AuthResponse> login(String email, String password) async {
    // Drop whatever the last session left behind before asking for a new one.
    // Signing in as a different person otherwise leaves the previous `tenantId`
    // and cached profile in prefs, and a failed login would leave the device
    // looking like the old session was still valid.
    await logout();

    if (!ConnectivityService.isCurrentlyOnline) {
      final reachable = await ConnectivityService.checkInternetReachability();
      if (!reachable) {
        throw Exception('NO_INTERNET');
      }
    }

    try {
      final response = await _dio.post(
        '/auth/login',
        data: LoginRequest(email: email, password: password).toJson(),
      );
      final authResponse = AuthResponse.fromJson(response.data);

      if (authResponse.isAuthenticated && authResponse.accessToken != null) {
        await _saveToken(authResponse.accessToken!);
        await _saveRefreshToken(authResponse.refreshToken);
        await _saveTenantIdFromToken(authResponse.accessToken!);
        if (authResponse.tenant != null && authResponse.tenant!.name.isNotEmpty) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('shopName', authResponse.tenant!.name);
          await prefs.setString('tenantName', authResponse.tenant!.name);
        }
        if (authResponse.user != null) {
          await saveUserData(authResponse.user!);
        }
      }

      return authResponse;
    } on DioException catch (e) {
      throw Exception(_messageFrom(e, 'Login failed'));
    }
  }

  // ── Registration ────────────────────────────────────────────────────────────

  /// Calls `POST /auth/register` to create a new business, then signs in.
  ///
  /// The register response carries a usable token but no `user` object, and the
  /// app needs the profile for the header, the audit trail and the permission
  /// checks on every screen. Rather than reconstruct half a session from the
  /// token's claims, this hands straight over to [login], which already stores
  /// the token, the tenant id and the full profile the same way it does for
  /// everyone else. One extra round trip, once, in exchange for a signed-up
  /// owner landing in exactly the state a returning owner does.
  Future<AuthResponse> register(RegisterRequest request) async {
    if (!ConnectivityService.isCurrentlyOnline) {
      final reachable = await ConnectivityService.checkInternetReachability();
      if (!reachable) {
        throw Exception('NO_INTERNET');
      }
    }

    try {
      await _dio.post('/auth/register', data: request.toJson());
    } on DioException catch (e) {
      throw Exception(_messageFrom(e, 'Registration failed'));
    }
    return login(request.email, request.password);
  }

  /// Pulls the human-readable reason out of an error response.
  ///
  /// The backend answers in two shapes. `AuthController` returns just
  /// `{"error": "Registration could not be completed…"}`, while validation and
  /// business-rule failures arrive as
  /// `{"status":400,"error":"Bad Request","message":"password: size must be
  /// between 8 and 100"}`.
  ///
  /// `message` is checked first for that reason: in the second shape `error`
  /// holds the HTTP reason phrase, so reading it first would show the user
  /// "Bad Request" and throw away the sentence that says what to change.
  String _messageFrom(DioException e, String fallback) {
    if (ConnectivityService.isConnectionError(e)) {
      ConnectivityService.reportRequestFailure();
      return 'NO_INTERNET';
    }
    final data = e.response?.data;
    if (data is Map) {
      for (final reason in [data['message'], data['error']]) {
        if (reason is String && reason.trim().isNotEmpty) return reason.trim();
      }
    }
    return fallback;
  }

  // ── Token / user persistence ────────────────────────────────────────────────

  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  /// Keeps the refresh token, which is what lets a session outlive its access
  /// token.
  ///
  /// The backend has issued one since the first day of multi-tenancy and this
  /// app parsed it into [AuthResponse] and then dropped it on the floor, so the
  /// hour-long access token was the whole session and every user was signed out
  /// on the hour. Stored under a key of its own rather than beside `token`,
  /// because [SessionRefresher] needs it precisely when `token` is being
  /// replaced.
  Future<void> _saveRefreshToken(String? refreshToken) async {
    if (refreshToken == null || refreshToken.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('refreshToken', refreshToken);
  }

  Future<void> _saveTenantIdFromToken(String token) async {
    try {
      final decoded = JwtDecoder.decode(token);
      final tenantId = decoded['tenantId'];
      if (tenantId != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('tenantId', tenantId.toString());
      }
    } catch (_) {
      // Non-critical — the token still works without persisting tenantId.
    }
  }

  Future<void> saveUserData(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userId', user.userId);
    await prefs.setString('firstName', user.firstName);
    await prefs.setString('lastName', user.lastName);
    await prefs.setString('email', user.email);
    await prefs.setString('gender', user.gender);
    await prefs.setString('mobile', user.mobile);
    await prefs.setString('country', user.country);
    await prefs.setString('city', user.city);
    await prefs.setString('address', user.address);
    await prefs.setStringList('roles', user.roles);
    await prefs.setStringList('permissions', user.permissions);
  }

  Future<UserModel?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('userId');
    if (userId == null) return null;

    return UserModel(
      userId: userId,
      firstName: prefs.getString('firstName') ?? '',
      lastName: prefs.getString('lastName') ?? '',
      email: prefs.getString('email') ?? '',
      gender: prefs.getString('gender') ?? '',
      mobile: prefs.getString('mobile') ?? '',
      country: prefs.getString('country') ?? '',
      city: prefs.getString('city') ?? '',
      address: prefs.getString('address') ?? '',
      roles: prefs.getStringList('roles') ?? [],
      permissions: prefs.getStringList('permissions') ?? [],
      deleted: false,
      created_date: prefs.getString('created_date'),
      created_time: prefs.getString('created_time'),
      updated_date: prefs.getString('updated_date'),
      updated_time: prefs.getString('updated_time'),
    );
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    // Left behind, this outlives the sign-out by up to thirty days and the next
    // 401 renews the session of whoever just signed out.
    await prefs.remove('refreshToken');
    await prefs.remove('tenantId');
    await prefs.remove('userId');
    await prefs.remove('firstName');
    await prefs.remove('lastName');
    await prefs.remove('email');
    await prefs.remove('gender');
    await prefs.remove('mobile');
    await prefs.remove('country');
    await prefs.remove('city');
    await prefs.remove('address');
    await prefs.remove('roles');
    await prefs.remove('permissions');
    await prefs.remove('setup_completed');
  }

  /// Whether this device still has a usable session, renewing it if it can.
  ///
  /// Called when the app opens. An expired access token is not the end of a
  /// session any more — that is the whole point of the refresh token — so
  /// returning false here on expiry alone would put the login screen in front of
  /// anyone who had not opened the app in the last hour, while a perfectly good
  /// refresh token sat unused on the device.
  Future<bool> validateToken() async {
    try {
      final token = await getToken();
      if (token == null || token.isEmpty) return false;
      if (!JwtDecoder.isExpired(token)) return true;

      // Opening the app offline must not sign the user out: a refresh that
      // cannot reach the server says nothing about the session. Keep it; the
      // first request once online gets a 401 and renews it then (or signs out
      // if the server really has revoked it).
      final result = await SessionRefresher.refreshWithResult();
      return result != RefreshResult.rejected;
    } catch (e) {
      return false;
    }
  }
}