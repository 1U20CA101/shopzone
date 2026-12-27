/// Compile-time environment configuration.
///
/// Values are supplied with `--dart-define-from-file=config/dev.json`
/// (or `config/prod.json`) so API endpoints never live inside business logic.
abstract final class AppConfig {
  /// Base URL for the future REST backend.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://dev-api.shopzone.example/v1',
  );

  /// When true, repositories serve local mock data instead of calling the API.
  static const bool useMockData = bool.fromEnvironment(
    'USE_MOCK_DATA',
    defaultValue: true,
  );

  /// True for release builds targeting the production backend.
  static const bool isProduction = bool.fromEnvironment(
    'PRODUCTION',
    defaultValue: false,
  );
}
