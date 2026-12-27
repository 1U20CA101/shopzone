import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopzone/core/errors/error_mapper.dart';
import 'package:shopzone/core/errors/failure.dart';
import 'package:shopzone/core/errors/result.dart';

DioException _dioError({
  DioExceptionType type = DioExceptionType.badResponse,
  int? statusCode,
  Object? data,
}) {
  return DioException(
    requestOptions: RequestOptions(path: '/products'),
    type: type,
    response: statusCode == null && data == null
        ? null
        : Response<dynamic>(
            requestOptions: RequestOptions(path: '/products'),
            statusCode: statusCode,
            data: data,
          ),
  );
}

void main() {
  group('ErrorMapper.fromDioException', () {
    test('maps timeouts to NetworkFailure', () {
      for (final DioExceptionType type in <DioExceptionType>[
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.transformTimeout,
      ]) {
        final Failure failure = ErrorMapper.fromDioException(
          _dioError(type: type),
        );
        expect(failure, isA<NetworkFailure>());
        expect(failure.code, type.name);
      }
    });

    test('maps 401 and 403 responses to AuthFailure with backend message', () {
      final Failure failure = ErrorMapper.fromDioException(
        _dioError(
          statusCode: 401,
          data: <String, Object?>{'message': 'Token expired'},
        ),
      );
      expect(failure, isA<AuthFailure>());
      expect(failure.message, 'Token expired');
      expect(failure.code, '401');
    });

    test('maps 400 and 422 responses to ValidationFailure', () {
      final Failure failure = ErrorMapper.fromDioException(
        _dioError(
          statusCode: 422,
          data: <String, Object?>{'error': 'Invalid coupon code'},
        ),
      );
      expect(failure, isA<ValidationFailure>());
      expect(failure.message, 'Invalid coupon code');
      expect(failure.code, '422');
    });

    test('maps 404 and 5xx responses to ServerFailure', () {
      final Failure notFound = ErrorMapper.fromDioException(
        _dioError(statusCode: 404),
      );
      expect(notFound, isA<ServerFailure>());
      expect(notFound.code, '404');
      expect(notFound.message, contains('not found'));

      final Failure unavailable = ErrorMapper.fromDioException(
        _dioError(
          statusCode: 503,
          data: <String, Object?>{'error': 'Maintenance window'},
        ),
      );
      expect(unavailable, isA<ServerFailure>());
      expect(unavailable.message, 'Maintenance window');
      expect(unavailable.code, '503');
    });
  });

  group('ErrorMapper.fromObject', () {
    test('keeps existing failures unchanged', () {
      const Failure failure = CacheFailure('Disk unavailable', 'cache');
      expect(ErrorMapper.fromObject(failure), same(failure));
    });

    test('maps parsing errors to ServerFailure', () {
      final Failure failure = ErrorMapper.fromObject(
        const FormatException('Unexpected token'),
      );
      expect(failure, isA<ServerFailure>());
      expect(failure.code, 'invalid_format');
    });

    test('maps unknown errors to UnknownFailure', () {
      expect(ErrorMapper.fromObject(StateError('boom')), isA<UnknownFailure>());
    });
  });

  group('Result', () {
    test('fold and map operate on success values', () {
      const Result<int> result = Success<int>(21);
      expect(result.isSuccess, isTrue);
      expect(result.isFailure, isFalse);
      expect(result.dataOrNull, 21);
      expect(result.failureOrNull, isNull);

      final Result<String> mapped = result.map<String>(
        (int value) => 'Value: ${value * 2}',
      );
      expect(
        mapped.fold<String>(
          onSuccess: (String data) => data,
          onFailure: (Failure failure) => failure.message,
        ),
        'Value: 42',
      );
    });

    test('map leaves failures untouched', () {
      const Failure failure = NetworkFailure('Offline', 'offline');
      const Result<int> result = FailureResult<int>(failure);
      expect(result.isFailure, isTrue);
      expect(result.dataOrNull, isNull);
      expect(result.failureOrNull, same(failure));

      final Result<String> mapped = result.map<String>((int value) => '$value');
      expect(mapped.failureOrNull, same(failure));
    });
  });
}
