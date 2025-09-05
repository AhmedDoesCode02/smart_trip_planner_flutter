import 'package:freezed_annotation/freezed_annotation.dart';
import '../errors/failures.dart';

part 'result.freezed.dart';

/// Result type for handling success and failure states
@freezed
class Result<T> with _$Result<T> {
  const Result._();
  
  const factory Result.success(T data) = Success<T>;
  const factory Result.failure(Failure failure) = Failed<T>;

  /// Returns true if the result is a success
  bool get isSuccess => this is Success<T>;

  /// Returns true if the result is a failure
  bool get isFailure => this is Failed<T>;

  /// Gets the data if success, null otherwise
  T? get data => when(
        success: (data) => data,
        failure: (_) => null,
      );

  /// Gets the failure if failed, null otherwise
  Failure? get failure => when(
        success: (_) => null,
        failure: (failure) => failure,
      );

  /// Transforms the success value using the provided function
  Result<R> transform<R>(R Function(T) transform) {
    return when(
      success: (data) => Result.success(transform(data)),
      failure: (failure) => Result.failure(failure),
    );
  }

  /// Chains another result-returning operation
  Result<R> flatMap<R>(Result<R> Function(T) transform) {
    return when(
      success: (data) => transform(data),
      failure: (failure) => Result.failure(failure),
    );
  }

  /// Executes different functions based on success or failure
  R fold<R>(
    R Function(Failure) onFailure,
    R Function(T) onSuccess,
  ) {
    return when(
      success: onSuccess,
      failure: onFailure,
    );
  }
}