import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import '../errors/exceptions.dart';
import '../errors/failures.dart';
import 'logger.dart';

/// Utility class for handling errors and converting them to appropriate types
class ErrorHandler {
  /// Convert an exception to a Failure
  static Failure handleException(Object error, [StackTrace? stackTrace]) {
    AppLogger.error('Error occurred', error, stackTrace);

    if (error is AppException) {
      return _handleAppException(error);
    }

    if (error is DioException) {
      return _handleDioException(error);
    }

    if (error is SocketException) {
      return Failure.network(
        message: 'Network connection failed: ${error.message}',
        statusCode: null,
      );
    }

    if (error is TimeoutException) {
      return const Failure.network(
        message: 'Request timeout. Please check your connection and try again.',
        statusCode: 408,
      );
    }

    if (error is FormatException) {
      return Failure.jsonParse(
        message: 'Invalid data format: ${error.message}',
        rawJson: error.source?.toString(),
      );
    }

    // Unknown error
    return Failure.unknown(
      message: 'An unexpected error occurred: ${error.toString()}',
      error: error,
    );
  }

  /// Handle AppException types
  static Failure _handleAppException(AppException exception) {
    switch (exception.runtimeType) {
      case NetworkException:
        final networkEx = exception as NetworkException;
        return Failure.network(
          message: networkEx.message,
          statusCode: networkEx.statusCode,
        );

      case ServerException:
        final serverEx = exception as ServerException;
        return Failure.server(
          message: serverEx.message,
          statusCode: serverEx.statusCode,
        );

      case AuthenticationException:
        return Failure.authentication(message: exception.message);

      case RateLimitedException:
        final rateLimitEx = exception as RateLimitedException;
        return Failure.rateLimited(
          message: rateLimitEx.message,
          retryAfter: rateLimitEx.retryAfter,
        );

      case JsonParseException:
        final jsonEx = exception as JsonParseException;
        return Failure.jsonParse(
          message: jsonEx.message,
          rawJson: jsonEx.rawJson,
        );

      case ValidationException:
        final validationEx = exception as ValidationException;
        return Failure.validation(
          message: validationEx.message,
          fieldErrors: validationEx.fieldErrors,
        );

      case StorageException:
        return Failure.storage(message: exception.message);

      default:
        return Failure.unknown(
          message: exception.message,
          error: exception,
        );
    }
  }

  /// Handle Dio exceptions
  static Failure _handleDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const Failure.network(
          message: 'Connection timeout. Please check your internet connection.',
          statusCode: 408,
        );

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final message = _getStatusCodeMessage(statusCode);
        
        if (statusCode == 401) {
          return const Failure.authentication(
            message: 'Authentication failed. Please check your API key.',
          );
        } else if (statusCode == 429) {
          return const Failure.rateLimited(
            message: 'Rate limit exceeded. Please try again later.',
            retryAfter: Duration(minutes: 1),
          );
        } else if (statusCode != null && statusCode >= 500) {
          return Failure.server(
            message: message,
            statusCode: statusCode,
          );
        } else {
          return Failure.network(
            message: message,
            statusCode: statusCode,
          );
        }

      case DioExceptionType.cancel:
        return const Failure.unknown(
          message: 'Request was cancelled',
        );

      case DioExceptionType.connectionError:
        return const Failure.network(
          message: 'Connection error. Please check your internet connection.',
        );

      case DioExceptionType.badCertificate:
        return const Failure.network(
          message: 'Certificate error. Please check your connection security.',
        );

      case DioExceptionType.unknown:
      default:
        return Failure.unknown(
          message: 'Network error: ${error.message}',
          error: error,
        );
    }
  }

  /// Get user-friendly message for HTTP status codes
  static String _getStatusCodeMessage(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Bad request. Please check your input and try again.';
      case 401:
        return 'Authentication failed. Please check your credentials.';
      case 403:
        return 'Access forbidden. You don\'t have permission to perform this action.';
      case 404:
        return 'Resource not found. The requested item could not be found.';
      case 429:
        return 'Too many requests. Please wait before trying again.';
      case 500:
        return 'Server error. Please try again later.';
      case 502:
        return 'Bad gateway. The server is temporarily unavailable.';
      case 503:
        return 'Service unavailable. Please try again later.';
      case 504:
        return 'Gateway timeout. The server took too long to respond.';
      default:
        return 'An error occurred (Status: $statusCode). Please try again.';
    }
  }

  /// Execute an operation with retry logic and exponential backoff
  static Future<T> withRetry<T>(
    Future<T> Function() operation, {
    int maxRetries = 3,
    Duration initialDelay = const Duration(seconds: 1),
    double backoffMultiplier = 2.0,
    bool Function(Object)? retryIf,
  }) async {
    var delay = initialDelay;
    Object? lastError;

    for (int attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        return await operation();
      } catch (error) {
        lastError = error;

        // Check if we should retry
        if (attempt == maxRetries || (retryIf != null && !retryIf(error))) {
          rethrow;
        }

        // Log retry attempt
        AppLogger.warning(
          'Operation failed (attempt ${attempt + 1}/${maxRetries + 1}), retrying in ${delay.inMilliseconds}ms',
          error,
        );

        // Wait before retrying
        await Future.delayed(delay);
        delay = Duration(
          milliseconds: (delay.inMilliseconds * backoffMultiplier).round(),
        );
      }
    }

    // This should never be reached, but just in case
    throw lastError ?? Exception('Unknown error during retry operation');
  }

  /// Check if an error is retryable
  static bool isRetryableError(Object error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.connectionError:
          return true;
        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode;
          return statusCode != null && (statusCode >= 500 || statusCode == 429);
        default:
          return false;
      }
    }

    if (error is SocketException || error is TimeoutException) {
      return true;
    }

    if (error is NetworkException) {
      final statusCode = error.statusCode;
      return statusCode != null && (statusCode >= 500 || statusCode == 429);
    }

    return false;
  }

  /// Get user-friendly error message from a Failure
  static String getErrorMessage(Failure failure) {
    return failure.when(
      network: (message, statusCode) => message,
      server: (message, statusCode) => message,
      authentication: (message) => message,
      rateLimited: (message, retryAfter) => message,
      jsonParse: (message, rawJson) => message,
      validation: (message, fieldErrors) => message,
      storage: (message) => message,
      unknown: (message, error) => message,
    );
  }

  /// Get suggested actions for a Failure
  static List<String> getSuggestedActions(Failure failure) {
    return failure.when(
      network: (message, statusCode) => [
        'Check your internet connection',
        'Try again in a few moments',
        'Contact support if the problem persists',
      ],
      server: (message, statusCode) => [
        'Try again in a few minutes',
        'The server may be temporarily unavailable',
        'Contact support if the problem persists',
      ],
      authentication: (message) => [
        'Check your API key configuration',
        'Verify your account credentials',
        'Contact support for assistance',
      ],
      rateLimited: (message, retryAfter) => [
        'Wait ${retryAfter?.inMinutes ?? 1} minutes before trying again',
        'Consider reducing the frequency of requests',
        'Upgrade your plan for higher limits',
      ],
      jsonParse: (message, rawJson) => [
        'Try generating the itinerary again',
        'Check your internet connection',
        'Contact support if the problem persists',
      ],
      validation: (message, fieldErrors) => [
        'Check the highlighted fields',
        'Ensure all required information is provided',
        'Verify the format of your input',
      ],
      storage: (message) => [
        'Check available storage space',
        'Try restarting the app',
        'Clear app data if necessary',
      ],
      unknown: (message, error) => [
        'Try again in a few moments',
        'Restart the app if the problem persists',
        'Contact support for assistance',
      ],
    );
  }
}