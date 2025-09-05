/// Base exception class for all application exceptions
abstract class AppException implements Exception {
  const AppException(this.message, [this.cause]);

  final String message;
  final dynamic cause;

  @override
  String toString() => 'AppException: $message';
}

/// Exception thrown when network operations fail
class NetworkException extends AppException {
  const NetworkException(super.message, [super.cause, this.statusCode]);

  final int? statusCode;

  @override
  String toString() => 'NetworkException: $message (Status: $statusCode)';
}

/// Exception thrown when server returns an error
class ServerException extends AppException {
  const ServerException(super.message, [super.cause, this.statusCode]);

  final int? statusCode;

  @override
  String toString() => 'ServerException: $message (Status: $statusCode)';
}

/// Exception thrown when authentication fails
class AuthenticationException extends AppException {
  const AuthenticationException(super.message, [super.cause]);

  @override
  String toString() => 'AuthenticationException: $message';
}

/// Exception thrown when rate limits are exceeded
class RateLimitedException extends AppException {
  const RateLimitedException(super.message, [super.cause, this.retryAfter]);

  final Duration? retryAfter;

  @override
  String toString() => 'RateLimitedException: $message (Retry after: $retryAfter)';
}

/// Exception thrown when JSON parsing fails
class JsonParseException extends AppException {
  const JsonParseException(super.message, [super.cause, this.rawJson]);

  final String? rawJson;

  @override
  String toString() => 'JsonParseException: $message';
}

/// Exception thrown when data validation fails
class ValidationException extends AppException {
  const ValidationException(super.message, [super.cause, this.fieldErrors]);

  final Map<String, String>? fieldErrors;

  @override
  String toString() => 'ValidationException: $message';
}

/// Exception thrown when local storage operations fail
class StorageException extends AppException {
  const StorageException(super.message, [super.cause]);

  @override
  String toString() => 'StorageException: $message';
}

/// Exception thrown when AI agent operations fail
class AIAgentException extends AppException {
  const AIAgentException(super.message, [super.cause, this.tokenUsage]);

  final int? tokenUsage;

  @override
  String toString() => 'AIAgentException: $message';
}

/// Exception thrown when maps operations fail
class MapsException extends AppException {
  const MapsException(super.message, [super.cause]);

  @override
  String toString() => 'MapsException: $message';
}

/// Exception thrown when web search operations fail
class WebSearchException extends AppException {
  const WebSearchException(super.message, [super.cause, this.rateLimitInfo]);

  final Map<String, dynamic>? rateLimitInfo;

  @override
  String toString() => 'WebSearchException: $message';
}

/// Exception thrown when connectivity is lost
class ConnectivityException extends AppException {
  const ConnectivityException(super.message, [super.cause]);

  @override
  String toString() => 'ConnectivityException: $message';
}

/// Exception thrown for timeout operations
class TimeoutException extends AppException {
  const TimeoutException(super.message, [super.cause, this.duration]);

  final Duration? duration;

  @override
  String toString() => 'TimeoutException: $message (Duration: $duration)';
}

/// Exception thrown when AI service operations fail
class AIServiceException extends AppException {
  const AIServiceException(super.message, [super.cause, this.tokenUsage]);

  final int? tokenUsage;

  @override
  String toString() => 'AIServiceException: $message';
}

/// Exception thrown when JSON schema validation fails
class JsonValidationException extends AppException {
  const JsonValidationException(super.message, [super.cause, this.validationErrors]);

  final List<String>? validationErrors;

  @override
  String toString() => 'JsonValidationException: $message';
}

/// Exception thrown when LLM operations fail
class LLMException extends AppException {
  const LLMException(super.message, [super.cause, this.provider]);

  final String? provider;

  @override
  String toString() => 'LLMException: $message (Provider: $provider)';
}