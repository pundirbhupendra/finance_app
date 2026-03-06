import 'package:logger/logger.dart';

/// Application logger wrapper
class AppLogger {
  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      lineLength: 80,
      colors: true,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
  );
  static void d(String message) {
    _logger.d(message);
  }
  static void i(String message) {
    _logger.i(message);
  }

  /// Warning log
  static void w(String message) {
    _logger.w(message);
  }
  static void e(
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    _logger.e(message, error: error, stackTrace: stackTrace);
  }

  /// Fatal log
  static void f(
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    _logger.f(message, error: error, stackTrace: stackTrace);
  }
}
