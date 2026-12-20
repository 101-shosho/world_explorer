import 'package:dio/dio.dart';

/// One readable error for the whole app. The UI never sees a raw DioException.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  factory ApiException.fromDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException('The connection timed out. Please try again.');
      case DioExceptionType.connectionError:
        return const ApiException('No internet connection.');
      case DioExceptionType.badCertificate:
        return const ApiException('The server certificate is not trusted.');
      case DioExceptionType.cancel:
        return const ApiException('The request was cancelled.');
      case DioExceptionType.badResponse:
        return ApiException(
          _messageFromResponse(error.response),
          statusCode: error.response?.statusCode,
        );
      default:
        return const ApiException('Something went wrong. Please try again.');
    }
  }

  static String _messageFromResponse(Response<dynamic>? response) {
    // OpenRouter explains its mistakes in an `error` object.
    final body = response?.data;
    if (body is Map<String, dynamic>) {
      final error = body['error'];
      if (error is Map<String, dynamic>) {
        final message = error['message'];
        if (message is String && message.isNotEmpty) return message;
      }
    }

    final status = response?.statusCode ?? 0;
    if (status == 401) return 'Not authorized. Check your API key.';
    if (status == 402) return 'This model needs credits.';
    if (status == 404) return 'We could not find what you asked for.';
    if (status == 429) return 'Too many requests. Please wait a moment.';
    if (status >= 500) return 'The server has a problem. Try again later.';
    return 'The request failed (code $status).';
  }
}

String messageOf(Object error) =>
    error is ApiException ? error.message : 'Something went wrong.';
