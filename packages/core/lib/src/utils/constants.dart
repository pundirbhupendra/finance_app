class AppConstants {
  const AppConstants._();

  // API
  static const String apiTimeout = '30';
  static const int apiTimeoutSeconds = 30;

  // Pagination
  static const int defaultPageSize = 20;

  // Cache
  static const Duration cacheExpiry = Duration(hours: 24);

  // Sync
  static const int maxSyncRetries = 5;
  static const Duration syncRetryDelay = Duration(seconds: 2);
}

/// Environment configuration
class Environment {
  const Environment._();

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  static const String environment = String.fromEnvironment(
    'ENVIRONMENT',
    defaultValue: 'dev',
  );

  static bool get isDev => environment == 'dev';
  static bool get isStaging => environment == 'staging';
  static bool get isProd => environment == 'prod';
}
