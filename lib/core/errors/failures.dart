import 'package:freezed_annotation/freezed_annotation.dart';

part 'failures.freezed.dart';

/// Base class for all failures in the application
@freezed
class Failure with _$Failure {
  const factory Failure.network({
    required String message,
    int? statusCode,
  }) = NetworkFailure;

  const factory Failure.server({
    required String message,
    int? statusCode,
  }) = ServerFailure;

  const factory Failure.authentication({
    required String message,
  }) = AuthenticationFailure;

  const factory Failure.rateLimited({
    required String message,
    Duration? retryAfter,
  }) = RateLimitedFailure;

  const factory Failure.jsonParse({
    required String message,
    String? rawJson,
  }) = JsonParseFailure;

  const factory Failure.validation({
    required String message,
    Map<String, String>? fieldErrors,
  }) = ValidationFailure;

  const factory Failure.storage({
    required String message,
  }) = StorageFailure;

  const factory Failure.unknown({
    required String message,
    Object? error,
  }) = UnknownFailure;
}