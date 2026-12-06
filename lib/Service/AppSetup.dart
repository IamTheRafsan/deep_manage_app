import 'dart:async';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import '../Bloc/Authentication/AuthEvent.dart';
import 'ConnectivityService.dart';
import 'GlobalBloc.dart';
import 'SessionRefresher.dart';

class AppSetup{

  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://shopaide.aloqbd.com', // VPS Server
    //defaultValue: 'http://10.0.2.2:8083',    // Android Emulator
    // defaultValue: 'http://127.0.0.1:8083',   // Chrome
  );

  //Dio
  static Dio createDio(){

    final dio = Dio(
      BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
          headers: {'Content-Type': 'application/json', 'Accept': 'application/json',},
      ),
    );


    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Only fill in the stored session token when the caller has not
          // supplied its own. Assigning unconditionally overwrites a header the
          // caller set deliberately with whatever prefs happen to hold, and the
          // server answers a token it did not expect with a 401 — which the
          // error handler below escalates into a forced logout.
          if (!options.headers.containsKey('Authorization')) {
            final prefs = await SharedPreferences.getInstance();
            final token = prefs.getString('token');

            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }

          if (kDebugMode) {
            print('🌐 Request: ${options.method} ${options.path}');
            // Intentionally omit headers & body to avoid leaking tokens.
          }

          return handler.next(options);
        },
        onResponse: (response, handler) {
          if (kDebugMode) {
            print('✅ Response: ${response.statusCode} ${response.requestOptions.path}');
          }
          return handler.next(response);
        },
        onError: (DioException error, handler) async {
          if (ConnectivityService.isConnectionError(error)) {
            // Verify before going offline: a slow or restarting server fails
            // the same way as a dropped connection.
            unawaited(ConnectivityService.reportRequestFailure());
          }

          if (kDebugMode) {
            print('❌ Error: ${error.response?.statusCode} ${error.requestOptions.path}');
          }

          // A 401 on an authenticated endpoint means the access token is expired
          // A 401 or 403 status code on an authenticated endpoint means the access token is expired
          // or missing valid authorization claims. Attempt to refresh the session first. If refresh
          // fails, log out and redirect to LoginScreen.
          final statusCode = error.response?.statusCode;
          if (statusCode == 401 &&
              !_isAuthRoute(error.requestOptions.path)) {

            if (await SessionRefresher.refresh()) {
              try {
                return handler.resolve(await _retry(dio, error.requestOptions));
              } on DioException catch (retryError) {
                final retryStatus = retryError.response?.statusCode;
                if (retryStatus == 401) {
                  if (kDebugMode) print("⚠️ Session refused after refresh ($retryStatus). Signing out.");
                  await _endSession();
                  return; // Don't propagate error to screen UI on logout
                }
                return handler.next(retryError);
              }
            }

            if (kDebugMode) print("⚠️ Session expired and could not be renewed. Signing out.");
            await _endSession();
            return; // Don't propagate error to screen UI on logout
          }

          return handler.next(error);
        },
      ),
    );

    return dio;

  }

  /// Sign-in, sign-up and refresh, which carry their own credentials.
  ///
  /// Excluded from the 401 handling above for two separate reasons. Refreshing
  /// in response to a failed refresh is unbounded recursion. And a mistyped
  /// password also comes back as a 401 — the old handler took that as an
  /// expired session and fired a logout at someone who was not logged in.
  static bool _isAuthRoute(String path) => path.startsWith('/auth/');

  /// Replays a request that was refused, now that the session has been renewed.
  ///
  /// [Dio.fetch] dispatches without running the interceptor chain, so this
  /// cannot loop back into the handler that called it. That also means the
  /// `Authorization` header has to be replaced here: nothing else will, and the
  /// options still carry the token that was just rejected.
  static Future<Response<dynamic>> _retry(
      Dio dio, RequestOptions options) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    options.headers['Authorization'] = 'Bearer $token';
    return dio.fetch(options);
  }

  /// Clears the session and returns the app to the login screen.
  ///
  /// The refresh token goes too. Leaving it behind would have the app try to
  /// renew a session with the credential that just failed to renew it, on every
  /// 401, for as long as it sat in storage.
  static Future<void> _endSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('refreshToken');

    GlobalBloc.authBloc?.add(SessionExpiredEvent());
  }
}