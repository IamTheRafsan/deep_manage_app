import 'package:dio/dio.dart';

class ErrorHandler {
  static String parseErrorMessage(dynamic error) {
    if (error is DioException) {
      if (error.response?.data != null) {
        final data = error.response!.data;
        if (data is Map) {
          if (data.containsKey('message') && data['message'] != null && data['message'].toString().isNotEmpty) {
            final msg = data['message'].toString();
            if (msg.contains('uk_purchase_tenant_reference') || msg.contains('Duplicate entry')) {
              return "Purchase reference already exists. Please enter a unique reference number.";
            }
            return msg;
          }
          if (data.containsKey('error') && data['error'] != null && data['error'].toString().isNotEmpty) {
            return data['error'].toString();
          }
        }
        if (data is String && data.isNotEmpty && !data.contains('<!DOCTYPE html>')) {
          return data;
        }
      }
      if (error.response?.statusCode == 400) {
        return "Invalid request data or duplicate reference. Please check your purchase details.";
      }
      if (error.response?.statusMessage != null && error.response!.statusMessage!.isNotEmpty) {
        return error.response!.statusMessage!;
      }
      if (error.message != null && error.message!.isNotEmpty && !error.message!.startsWith('DioException')) {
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
