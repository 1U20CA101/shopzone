/// Domain-level failures mapped from infrastructure errors.
///
/// Repositories and services return [Failure]s instead of leaking Dio,
/// platform or parsing exceptions into the presentation layer.
sealed class Failure implements Exception {
  const Failure(this.message, [this.code]);

  /// Human-readable message that can be shown to the user.
  final String message;

  /// Optional machine-readable code (HTTP status, backend error code, ...).
  final String? code;

  @override
  String toString() =>
      '$runtimeType(${code == null ? '' : 'code: $code, '}message: $message)';
}

/// No connectivity, timeout or cancelled request.
final class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'Please check your connection and try again.',
    super.code,
  ]);
}

/// Backend responded with an error status or invalid payload.
final class ServerFailure extends Failure {
  const ServerFailure([
    super.message = 'Something went wrong on our side. Please try again.',
    super.code,
  ]);
}

/// Local persistence (SharedPreferences, cache) failed.
final class CacheFailure extends Failure {
  const CacheFailure([
    super.message = 'We could not access local storage on this device.',
    super.code,
  ]);
}

/// User input or request validation failed.
final class ValidationFailure extends Failure {
  const ValidationFailure([
    super.message = 'Please review the highlighted fields.',
    super.code,
  ]);
}

/// Authentication or authorization failed.
final class AuthFailure extends Failure {
  const AuthFailure([
    super.message = 'Your session has expired. Please sign in again.',
    super.code,
  ]);
}

/// Anything unexpected.
final class UnknownFailure extends Failure {
  const UnknownFailure([
    super.message = 'An unexpected error occurred. Please try again.',
    super.code,
  ]);
}
