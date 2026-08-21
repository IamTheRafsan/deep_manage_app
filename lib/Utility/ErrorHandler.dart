import 'package:dio/dio.dart';

class ErrorHandler {
  static String parseErrorMessage(dynamic error) {
    if (error is DioException) {
      if (error.response?.data != null) {
        final data = error.response!.data;
        if (data is Map) {
          if (data.containsKey('message') && data['message'] != null && data['message'].toString().isNotEmpty) {
            final msg = data['message'].toString();
            if (msg.contains('uk_purchase_tenant_reference') || msg.contains('uk_stock_adj') || msg.contains('Duplicate entry') || msg.contains('reference')) {
              return "Reference number already exists. Please enter a unique reference.";
            }
            if (msg.contains('Warehouse not found')) {
              return "Selected warehouse could not be found. Please select a valid warehouse.";
            }
            if (msg.contains('Duplicate products are not allowed')) {
              return "Duplicate products are not allowed in a single transfer request.";
            }
            if (msg.contains('uk_accounts_email') || msg.contains('email')) {
              return "This email address is already registered.";
            }
            if (msg.contains('adjustedBy:') || msg.contains('Adjusted by not found')) {
              return "User session issue. Please relogin to record stock adjustments.";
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
        return "Invalid request data. Please check your inputs and try again.";
      }
      if (error.response?.statusCode == 403) {
        return "You do not have permission to perform this action.";
      }
      if (error.response?.statusCode == 404) {
        return "The requested record was not found.";
      }
      if (error.response?.statusCode == 409) {
        return "A conflict occurred. This record or reference already exists.";
      }
      if (error.response?.statusCode == 500) {
        return "A server error occurred. Please try again or contact support.";
      }
      if (error.response?.statusMessage != null && error.response!.statusMessage!.isNotEmpty) {
        return error.response!.statusMessage!;
      }
      if (error.type == DioExceptionType.connectionTimeout || error.type == DioExceptionType.receiveTimeout) {
        return "Connection timed out. Please check your internet connection.";
      }
      if (error.type == DioExceptionType.connectionError) {
        return "Unable to connect to server. Please check your network connection.";
      }
    }

    final String raw = error.toString();

    if (raw.contains("is not a subtype of type")) {
      return "Unable to parse server response. Please ensure your backend is up to date and try again.";
    }

    if (raw.contains("adjustedBy:") || raw.contains("Adjusted by not found")) {
      return "User authentication issue. Please check your session and try again.";
    }

    String msg = raw;
    if (msg.startsWith('Exception: ')) {
      msg = msg.substring(11);
    }
    if (msg.contains('Instance of')) {
      return "An unexpected error occurred. Please try again.";
    }
    return msg;
  }
}
