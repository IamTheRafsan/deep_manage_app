import 'package:dio/dio.dart';

class ErrorHandler {
  static String parseErrorMessage(dynamic error) {
    if (error is DioException) {
      if (error.response?.data != null) {
        final data = error.response!.data;
        if (data is Map && data.containsKey('message') && data['message'] != null && data['message'].toString().isNotEmpty) {
          return data['message'].toString();
        }
        if (data is String && data.isNotEmpty) {
          return data;
        }
      }
      if (error.message != null && error.message!.isNotEmpty) {
        return error.message!;
      }
    }
    String msg = error.toString();
    if (msg.startsWith('Exception: ')) {
      msg = msg.substring(11);
    }
    return msg;
  }
}
