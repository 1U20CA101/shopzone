import 'package:dio/dio.dart';

import '../errors/error_mapper.dart';
import '../errors/failure.dart';
import '../errors/result.dart';

/// Converts a decoded JSON payload into a typed model.
typedef JsonDecoder<T> = T Function(Object? json);

/// Thin, typed wrapper around [Dio].
///
/// Every request returns a [Result] so callers never receive raw Dio
/// exceptions. Feature repositories depend on this client (or, while mock
/// data is enabled, on their local mock data source).
class ApiClient {
  const ApiClient(this._dio);

  final Dio _dio;

  /// Performs a `GET` request and decodes the response body.
  Future<Result<T>> get<T>(
    String path, {
    required JsonDecoder<T> decoder,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) {
    return _send<T>(
      () => _dio.get<Object?>(
        path,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      ),
      decoder,
    );
  }

  /// Performs a `POST` request and decodes the response body.
  Future<Result<T>> post<T>(
    String path, {
    required JsonDecoder<T> decoder,
    Object? data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) {
    return _send<T>(
      () => _dio.post<Object?>(
        path,
        data: data,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      ),
      decoder,
    );
  }

  /// Performs a `PUT` request and decodes the response body.
  Future<Result<T>> put<T>(
    String path, {
    required JsonDecoder<T> decoder,
    Object? data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) {
    return _send<T>(
      () => _dio.put<Object?>(
        path,
        data: data,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      ),
      decoder,
    );
  }

  /// Performs a `DELETE` request and decodes the response body.
  Future<Result<T>> delete<T>(
    String path, {
    required JsonDecoder<T> decoder,
    Object? data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) {
    return _send<T>(
      () => _dio.delete<Object?>(
        path,
        data: data,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      ),
      decoder,
    );
  }

  Future<Result<T>> _send<T>(
    Future<Response<Object?>> Function() request,
    JsonDecoder<T> decoder,
  ) async {
    try {
      final Response<Object?> response = await request();
      return Success<T>(decoder(response.data));
    } on DioException catch (error) {
      return FailureResult<T>(ErrorMapper.fromDioException(error));
    } on FormatException catch (error) {
      return FailureResult<T>(ServerFailure(error.message, 'invalid_format'));
    } on TypeError catch (_) {
      return FailureResult<T>(
        const ServerFailure('Unexpected response format.', 'invalid_format'),
      );
    } catch (error) {
      return FailureResult<T>(ErrorMapper.fromObject(error));
    }
  }
}
