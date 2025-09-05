import 'dart:async';
import '../errors/failures.dart';
import 'logger.dart';

/// Recovery strategy for different types of errors
enum RecoveryStrategy {
  retry,
  fallback,
  ignore,
  userAction,
}

/// Recovery action that can be taken for an error
class RecoveryAction {
  const RecoveryAction({
    required this.strategy,
    required this.description,
    this.action,
    this.retryDelay,
    this.maxRetries,
  });

  final RecoveryStrategy strategy;
  final String description;
  final Future<void> Function()? action;
  final Duration? retryDelay;
  final int? maxRetries;
}

/// Circuit breaker pattern implementation for error recovery
class CircuitBreaker {
  CircuitBreaker({
    required this.name,
    this.failureThreshold = 5,
    this.recoveryTimeout = const Duration(minutes: 1),
    this.monitoringPeriod = const Duration(minutes: 5),
  });

  final String name;
  final int failureThreshold;
  final Duration recoveryTimeout;
  final Duration monitoringPeriod;

  int _failureCount = 0;
  DateTime? _lastFailureTime;
  DateTime? _circuitOpenTime;
  CircuitState _state = CircuitState.closed;

  /// Current state of the circuit breaker
  CircuitState get state => _state;

  /// Execute an operation through the circuit breaker
  Future<T> execute<T>(Future<T> Function() operation) async {
    if (_state == CircuitState.open) {
      if (_shouldAttemptReset()) {
        _state = CircuitState.halfOpen;
        AppLogger.info('Circuit breaker [$name] transitioning to half-open');
      } else {
        throw Exception('Circuit breaker [$name] is open');
      }
    }

    try {
      final result = await operation();
      _onSuccess();
      return result;
    } catch (error) {
      _onFailure();
      rethrow;
    }
  }

  /// Check if we should attempt to reset the circuit
  bool _shouldAttemptReset() {
    if (_circuitOpenTime == null) return false;
    return DateTime.now().difference(_circuitOpenTime!) > recoveryTimeout;
  }

  /// Handle successful operation
  void _onSuccess() {
    _failureCount = 0;
    _lastFailureTime = null;
    if (_state == CircuitState.halfOpen) {
      _state = CircuitState.closed;
      _circuitOpenTime = null;
      AppLogger.info('Circuit breaker [$name] reset to closed');
    }
  }

  /// Handle failed operation
  void _onFailure() {
    _failureCount++;
    _lastFailureTime = DateTime.now();

    if (_state == CircuitState.halfOpen) {
      _state = CircuitState.open;
      _circuitOpenTime = DateTime.now();
      AppLogger.warning('Circuit breaker [$name] opened from half-open');
    } else if (_failureCount >= failureThreshold) {
      _state = CircuitState.open;
      _circuitOpenTime = DateTime.now();
      AppLogger.warning('Circuit breaker [$name] opened due to failure threshold');
    }
  }

  /// Reset the circuit breaker manually
  void reset() {
    _failureCount = 0;
    _lastFailureTime = null;
    _circuitOpenTime = null;
    _state = CircuitState.closed;
    AppLogger.info('Circuit breaker [$name] manually reset');
  }

  /// Get circuit breaker statistics
  Map<String, dynamic> getStats() {
    return {
      'name': name,
      'state': _state.name,
      'failureCount': _failureCount,
      'lastFailureTime': _lastFailureTime?.toIso8601String(),
      'circuitOpenTime': _circuitOpenTime?.toIso8601String(),
      'failureThreshold': failureThreshold,
    };
  }
}

/// Circuit breaker states
enum CircuitState {
  closed,
  open,
  halfOpen,
}

/// Error recovery manager
class ErrorRecoveryManager {
  static final Map<String, CircuitBreaker> _circuitBreakers = {};
  static final Map<Type, List<RecoveryAction>> _recoveryStrategies = {};

  /// Register a circuit breaker
  static CircuitBreaker registerCircuitBreaker(
    String name, {
    int failureThreshold = 5,
    Duration recoveryTimeout = const Duration(minutes: 1),
    Duration monitoringPeriod = const Duration(minutes: 5),
  }) {
    final circuitBreaker = CircuitBreaker(
      name: name,
      failureThreshold: failureThreshold,
      recoveryTimeout: recoveryTimeout,
      monitoringPeriod: monitoringPeriod,
    );

    _circuitBreakers[name] = circuitBreaker;
    return circuitBreaker;
  }

  /// Get a circuit breaker by name
  static CircuitBreaker? getCircuitBreaker(String name) {
    return _circuitBreakers[name];
  }

  /// Register recovery strategies for a failure type
  static void registerRecoveryStrategies(
    Type failureType,
    List<RecoveryAction> strategies,
  ) {
    _recoveryStrategies[failureType] = strategies;
  }

  /// Get recovery actions for a failure
  static List<RecoveryAction> getRecoveryActions(Failure failure) {
    final failureType = failure.runtimeType;
    final strategies = _recoveryStrategies[failureType] ?? [];

    if (strategies.isNotEmpty) {
      return strategies;
    }

    // Default recovery strategies based on failure type
    return failure.when(
      network: (message, statusCode) => [
        RecoveryAction(
          strategy: RecoveryStrategy.retry,
          description: 'Retry request',
          retryDelay: const Duration(seconds: 2),
          maxRetries: 3,
        ),
        const RecoveryAction(
          strategy: RecoveryStrategy.userAction,
          description: 'Check internet connection',
        ),
      ],
      server: (message, statusCode) => [
        RecoveryAction(
          strategy: RecoveryStrategy.retry,
          description: 'Retry after delay',
          retryDelay: const Duration(seconds: 5),
          maxRetries: 2,
        ),
        const RecoveryAction(
          strategy: RecoveryStrategy.userAction,
          description: 'Try again later',
        ),
      ],
      authentication: (message) => [
        const RecoveryAction(
          strategy: RecoveryStrategy.userAction,
          description: 'Check API key configuration',
        ),
      ],
      rateLimited: (message, retryAfter) => [
        RecoveryAction(
          strategy: RecoveryStrategy.retry,
          description: 'Wait and retry',
          retryDelay: retryAfter ?? const Duration(minutes: 1),
          maxRetries: 1,
        ),
      ],
      jsonParse: (message, rawJson) => [
        RecoveryAction(
          strategy: RecoveryStrategy.retry,
          description: 'Request new response',
          maxRetries: 2,
        ),
        const RecoveryAction(
          strategy: RecoveryStrategy.fallback,
          description: 'Use cached data if available',
        ),
      ],
      validation: (message, fieldErrors) => [
        const RecoveryAction(
          strategy: RecoveryStrategy.userAction,
          description: 'Fix validation errors',
        ),
      ],
      storage: (message) => [
        const RecoveryAction(
          strategy: RecoveryStrategy.userAction,
          description: 'Check storage space',
        ),
        const RecoveryAction(
          strategy: RecoveryStrategy.fallback,
          description: 'Use in-memory storage',
        ),
      ],
      unknown: (message, error) => [
        RecoveryAction(
          strategy: RecoveryStrategy.retry,
          description: 'Retry operation',
          retryDelay: const Duration(seconds: 1),
          maxRetries: 1,
        ),
        const RecoveryAction(
          strategy: RecoveryStrategy.userAction,
          description: 'Restart the app',
        ),
      ],
    );
  }

  /// Execute recovery action
  static Future<bool> executeRecovery(
    RecoveryAction action,
    Future<void> Function() originalOperation,
  ) async {
    try {
      switch (action.strategy) {
        case RecoveryStrategy.retry:
          if (action.retryDelay != null) {
            await Future.delayed(action.retryDelay!);
          }
          await originalOperation();
          return true;

        case RecoveryStrategy.fallback:
          if (action.action != null) {
            await action.action!();
            return true;
          }
          return false;

        case RecoveryStrategy.ignore:
          AppLogger.info('Ignoring error as per recovery strategy');
          return true;

        case RecoveryStrategy.userAction:
          // User action required - cannot be executed automatically
          return false;
      }
    } catch (error) {
      AppLogger.error('Recovery action failed', error);
      return false;
    }
  }

  /// Get all circuit breaker statistics
  static Map<String, dynamic> getAllCircuitBreakerStats() {
    return _circuitBreakers.map(
      (name, breaker) => MapEntry(name, breaker.getStats()),
    );
  }

  /// Reset all circuit breakers
  static void resetAllCircuitBreakers() {
    for (final breaker in _circuitBreakers.values) {
      breaker.reset();
    }
    AppLogger.info('All circuit breakers reset');
  }
}

/// Initialize default error recovery strategies
void initializeErrorRecovery() {
  // Register circuit breakers for different services
  ErrorRecoveryManager.registerCircuitBreaker(
    'ai_agent',
    failureThreshold: 3,
    recoveryTimeout: const Duration(minutes: 2),
  );

  ErrorRecoveryManager.registerCircuitBreaker(
    'web_search',
    failureThreshold: 5,
    recoveryTimeout: const Duration(minutes: 1),
  );

  ErrorRecoveryManager.registerCircuitBreaker(
    'local_storage',
    failureThreshold: 2,
    recoveryTimeout: const Duration(seconds: 30),
  );

  AppLogger.info('Error recovery initialized');
}