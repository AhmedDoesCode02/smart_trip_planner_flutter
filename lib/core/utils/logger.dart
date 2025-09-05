import 'package:logger/logger.dart';
import '../constants/app_constants.dart';

/// Application logger with different log levels
class AppLogger {
  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 2,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
      printEmojis: true,
      printTime: true,
    ),
  );

  /// Log debug messages
  static void debug(String message, [dynamic error, StackTrace? stackTrace]) {
    if (AppConstants.enableLogging) {
      _logger.d(message, error: error, stackTrace: stackTrace);
    }
  }

  /// Log info messages
  static void info(String message, [dynamic error, StackTrace? stackTrace]) {
    if (AppConstants.enableLogging) {
      _logger.i(message, error: error, stackTrace: stackTrace);
    }
  }

  /// Log warning messages
  static void warning(String message, [dynamic error, StackTrace? stackTrace]) {
    if (AppConstants.enableLogging) {
      _logger.w(message, error: error, stackTrace: stackTrace);
    }
  }

  /// Log error messages
  static void error(String message, [dynamic error, StackTrace? stackTrace]) {
    if (AppConstants.enableLogging) {
      _logger.e(message, error: error, stackTrace: stackTrace);
    }
  }

  /// Log fatal messages
  static void fatal(String message, [dynamic error, StackTrace? stackTrace]) {
    if (AppConstants.enableLogging) {
      _logger.f(message, error: error, stackTrace: stackTrace);
    }
  }
}