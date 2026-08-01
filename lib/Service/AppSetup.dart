import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../Bloc/Authentication/AuthBloc.dart';
import '../Bloc/Authentication/AuthEvent.dart';
import 'GlobalBloc.dart';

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

          if (error.response?.statusCode == 401) {
            final prefs = await SharedPreferences.getInstance();
            await prefs.remove('token');
            print("⚠️ Token expired. Removed locally.");

            GlobalBloc.authBloc?.add(LogoutEvent());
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
}