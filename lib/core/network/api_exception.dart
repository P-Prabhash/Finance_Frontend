import 'package:dio/dio.dart';

import '../../config/api_endpoints.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, dynamic>? errors;

  ApiException({
    required this.message,
    this.statusCode,
    this.errors,
  });

  factory ApiException.fromDioException(DioException e) {
    final code = e.response?.statusCode;
    final path = e.requestOptions.path;
    final body = e.response?.data;
    final errors = body is Map ? body['errors'] : null;
    final message = body is Map ? body['message'] : null;
    final detail = '$message $errors'.toLowerCase();
    final write = e.requestOptions.method != 'GET';
    String describe() {
      if (e.type == DioExceptionType.cancel) return 'Request cancelled.';
      if (e.type == DioExceptionType.badCertificate) {
        return 'Could not verify the server certificate.';
      }
      if (e.type == DioExceptionType.connectionError) {
        return 'Cannot reach the server. Check your internet connection and try again.';
      }
      if (code == 404 || code == 405) return 'API endpoint unavailable or invalid.';
      if (code == 401) {
        return path == ApiEndpoints.login
            ? 'Invalid email or password.'
            : 'Session expired. Please sign in again.';
      }
      if (path == ApiEndpoints.register &&
          (code == 409 || (detail.contains('email') &&
              RegExp('already|duplicate|exists').hasMatch(detail)))) {
        return 'Email already registered. Please sign in.';
      }
      if (RegExp('database|mysql|sqlalchemy').hasMatch(detail)) {
        return 'Database service unavailable. Please try again later.';
      }
      if (path == ApiEndpoints.health && code != 200) {
        return 'Server may be starting or unavailable. Please try again shortly.';
      }
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          code == 408 || code == 504) {
        return write
            ? 'Request timed out. Check whether it succeeded before submitting again.'
            : 'Connection timed out. Please try again.';
      }
      if (code != null && code >= 500) return 'Server temporarily unavailable.';
      if (code == 429) return 'Too many requests. Please wait before trying again.';
      if (code != null && code >= 400 && message is String && message.isNotEmpty) {
        return message;
      }
      return 'Unexpected server response. Please try again later.';
    }

    return ApiException(
      message: describe(),
      statusCode: code,
      errors: errors is Map<String, dynamic> ? errors : null,
    );
  }

  @override
  String toString() => message;
}
