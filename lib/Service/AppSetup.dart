import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../Bloc/Authentication/AuthBloc.dart';
import '../Bloc/Authentication/AuthEvent.dart';
import 'GlobalBloc.dart';
import 'SessionRefresher.dart';

class AppSetup{

  // Exposed so screens can build absolute URLs (e.g. product images) from
  // relative paths returned by the backend.
  static const String baseUrl =
      "http://10.0.2.2:8083";
      //"http://192.168.240.1:8083";//waydroid
      //"http://127.0.0.1:8083";//chrome
      //"http://192.168.0.108:8083";//physical phone
      //'http://151.158.159.18:8085';//Vps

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

          print('🌐 Request: ${options.method} ${options.path}');
          print('📤 Headers: ${options.headers}');
          if (options.data != null) {
            print('📦 Body: ${options.data}');
          }

          return handler.next(options);
        },
        onResponse: (response, handler) {
          print('✅ Response: ${response.statusCode} ${response.requestOptions.path}');
          print('📥 Data: ${response.data}');
          return handler.next(response);
        },
        onError: (DioException error, handler) async {

          print('❌ Error: ${error.response?.statusCode} ${error.requestOptions.path}');
          print('📥 Error Data: ${error.response?.data}');

          // A 401 used to mean one thing: throw the session away and send the
          // user back to the login screen. Since access tokens expire after an
          // hour, that happened to everyone, every hour, in the middle of
          // whatever they were doing. It is now the first question, not the
          // answer — try to renew the session, and only sign out if that fails.
          if (error.response?.statusCode == 401 &&
              !_isAuthRoute(error.requestOptions.path)) {

            if (await SessionRefresher.refresh()) {
              try {
                return handler.resolve(await _retry(dio, error.requestOptions));
              } on DioException catch (retryError) {
                // Refused again with a token minted seconds ago. The problem is
                // not the session, so signing the user out would be the wrong
                // diagnosis — unless it is another 401, which leaves nothing
                // else it could be.
                if (retryError.response?.statusCode == 401) {
                  await _endSession();
                }
                return handler.next(retryError);
              }
            }

            print("⚠️ Session could not be renewed. Signing out.");
            await _endSession();
          }

          if (error.response?.statusCode == 403) {
            print("?? Access forbidden - User doesn't have permission for ${error.requestOptions.path}");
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

    GlobalBloc.authBloc?.add(LogoutEvent());
  }
}