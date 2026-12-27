import 'package:dio/dio.dart';

import 'failure.dart';

/// Converts network and parsing exceptions into domain [Failure]s.
///
/// Keeping this mapping in one place means repositories never need to know
/// about Dio's exception types.
abstract final class ErrorMapper {
  /// Maps a [DioException] to the closest matching [Failure].
  static Failure fromDioException(DioException exception) {
    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return NetworkFailure(
          'The request timed out. Please try again.',
          exception.type.name,
        );
      case DioExceptionType.cancel:
        return const NetworkFailure('The request was cancelled.', 'cancelled');
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      case DioExceptionType.badCertificate:
        return const NetworkFailure(
          'A secure connection could not be established.',
          'bad_certificate',
        );
      case DioExceptionType.badResponse:
        return _fromResponse(exception.response);
      case DioExceptionType.unknown:
        return const NetworkFailure();
    }
  }

  /// Maps any thrown object to a [Failure].
  static Failure fromObject(Object error) {
    if (error is Failure) return error;
    if (error is DioException) return fromDioException(error);
    if (error is FormatException) {
      return const ServerFailure(
        'Unexpected response format.',
        'invalid_format',
      );
    }
    if (error is TypeError) {
      return const ServerFailure(
        'Unexpected response format.',
        'invalid_format',
      );
    }
    return const UnknownFailure();
  }

  static Failure _fromResponse(Response<dynamic>? response) {
    final int? statusCode = response?.statusCode;
    final String code = statusCode?.toString() ?? 'unknown';
    final String? message = _messageFrom(response?.data);

    if (statusCode == 401 || statusCode == 403) {
      return AuthFailure(
        message ?? 'You are not authorized to perform this action.',
        code,
      );
    }
    if (statusCode == 400 || statusCode == 422) {
      return ValidationFailure(
        message ?? 'Please review the submitted information.',
        code,
      );
    }
    if (statusCode == 404) {
      return ServerFailure(
        message ?? 'The requested resource was not found.',
        code,
      );
    }
    if (statusCode != null && statusCode >= 500) {
      return ServerFailure(
        message ?? 'The server is unavailable right now. Please try again.',
        code,
      );
    }
    return ServerFailure(
      message ?? 'The request could not be completed.',
      code,
    );
  }

  static String? _messageFrom(Object? data) {
    if (data is Map<String, Object?>) {
      final Object? message = data['message'] ?? data['error'];
      if (message is String && message.trim().isNotEmpty) {
        return message.trim();
      }
    }
    return null;
  }
}
