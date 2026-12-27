import 'failure.dart';

/// Lightweight result wrapper for operations that can fail with a [Failure].
///
/// Keeps data-layer errors explicit without throwing across layer boundaries.
sealed class Result<T> {
  const Result();

  /// Whether this result holds a value.
  bool get isSuccess => this is Success<T>;

  /// Whether this result holds a [Failure].
  bool get isFailure => this is FailureResult<T>;

  /// The value when successful, otherwise `null`.
  T? get dataOrNull => switch (this) {
    Success<T>(:final T data) => data,
    FailureResult<T>() => null,
  };

  /// The failure when unsuccessful, otherwise `null`.
  Failure? get failureOrNull => switch (this) {
    Success<T>() => null,
    FailureResult<T>(:final Failure failure) => failure,
  };

  /// Collapses both branches into a single value.
  R fold<R>({
    required R Function(T data) onSuccess,
    required R Function(Failure failure) onFailure,
  }) {
    return switch (this) {
      Success<T>(:final T data) => onSuccess(data),
      FailureResult<T>(:final Failure failure) => onFailure(failure),
    };
  }

  /// Transforms a successful value while leaving failures untouched.
  Result<R> map<R>(R Function(T data) transform) {
    return switch (this) {
      Success<T>(:final T data) => Success<R>(transform(data)),
      FailureResult<T>(:final Failure failure) => FailureResult<R>(failure),
    };
  }
}

/// A successful operation holding [data].
final class Success<T> extends Result<T> {
  const Success(this.data);

  final T data;
}

/// A failed operation holding a [Failure].
final class FailureResult<T> extends Result<T> {
  const FailureResult(this.failure);

  final Failure failure;
}
