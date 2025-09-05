import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import '../../core/utils/result.dart';
import '../../core/utils/logger.dart';
import '../../core/utils/error_handler.dart';
import '../../core/utils/error_recovery.dart';
import '../../core/config/ai_agent_config.dart';
import '../../core/errors/exceptions.dart';
import '../../domain/repositories/ai_agent_repository.dart';
import '../../domain/entities/entities.dart';
import '../services/ai_agent_orchestrator.dart';
import '../services/llm_client.dart';
import '../services/web_search_service.dart';

/// Implementation of AI agent repository with enhanced HTTP client and error handling
class AIAgentRepositoryImpl implements AIAgentRepository {
  AIAgentRepositoryImpl({
    AIAgentOrchestrator? orchestrator,
    Dio? httpClient,
  }) : _orchestrator = orchestrator ?? _createDefaultOrchestrator(),
       _httpClient = httpClient ?? _createHttpClient(),
       _circuitBreaker = ErrorRecoveryManager.getCircuitBreaker('ai_agent') ??
           ErrorRecoveryManager.registerCircuitBreaker('ai_agent');

  final AIAgentOrchestrator _orchestrator;
  final Dio _httpClient;
  final CircuitBreaker _circuitBreaker;

  /// Create default orchestrator with environment configuration
  static AIAgentOrchestrator _createDefaultOrchestrator() {
    final config = AIAgentConfigManager.getOrchestratorConfig();
    return AIAgentOrchestrator(config: config);
  }

  /// Create HTTP client with proper configuration and interceptors
  static Dio _createHttpClient() {
    final dio = Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 60),
      sendTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'User-Agent': 'TripsApp/1.0.0',
      },
    ));

    // Add retry interceptor with exponential backoff
    dio.interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) async {
          if (_shouldRetryRequest(error)) {
            final retryCount = error.requestOptions.extra['retryCount'] ?? 0;
            if (retryCount < 3) {
              error.requestOptions.extra['retryCount'] = retryCount + 1;
              
              // Exponential backoff: 1s, 2s, 4s
              final delay = Duration(seconds: 1 << retryCount);
              await Future.delayed(delay);
              
              AppLogger.info('Retrying request (attempt ${retryCount + 1}/3) after ${delay.inSeconds}s');
              
              try {
                final response = await dio.fetch(error.requestOptions);
                handler.resolve(response);
                return;
              } catch (e) {
                // Continue with original error if retry fails
              }
            }
          }
          handler.next(error);
        },
      ),
    );

    // Add authentication interceptor
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final apiKey = _getApiKeyForRequest(options.baseUrl);
          if (apiKey.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $apiKey';
          }
          handler.next(options);
        },
      ),
    );

    // Add logging interceptor for debugging
    dio.interceptors.add(
      LogInterceptor(
        requestBody: false, // Don't log request body in production
        responseBody: false, // Don't log response body in production
        logPrint: (obj) => AppLogger.debug(obj.toString()),
      ),
    );

    return dio;
  }

  /// Check if request should be retried based on error type
  static bool _shouldRetryRequest(DioException error) {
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

  /// Get API key for the given base URL
  static String _getApiKeyForRequest(String baseUrl) {
    try {
      final config = AIAgentConfigManager.getOrchestratorConfig();
      // This would be implemented based on the specific AI service
      // For now, return empty string as orchestrator handles authentication
      return '';
    } catch (e) {
      AppLogger.warning('Failed to get API key for $baseUrl: $e');
      return '';
    }
  }

  @override
  Stream<String> generateItinerary({
    required String prompt,
    String? previousItinerary,
    List<ChatMessage>? chatHistory,
  }) async* {
    try {
      AppLogger.info('Generating itinerary for prompt: $prompt');

      // Execute through circuit breaker for fault tolerance
      yield* _circuitBreaker.execute(() async* {
        final request = AIAgentRequest(
          prompt: prompt,
          type: AIRequestType.generateItinerary,
          previousItinerary: previousItinerary,
          chatHistory: chatHistory,
        );

        yield* _orchestrator.processRequestStream(request);
      }());
    } catch (e, stackTrace) {
      AppLogger.error('Failed to generate itinerary', error: e, stackTrace: stackTrace);
      
      // Handle specific error types with appropriate recovery
      final failure = ErrorHandler.handleException(e, stackTrace);
      final errorMessage = _getErrorMessageForUser(failure);
      
      yield 'Error: $errorMessage';
    }
  }

  @override
  Stream<String> refineItinerary({
    required String prompt,
    required String currentItinerary,
    required List<ChatMessage> chatHistory,
  }) async* {
    try {
      AppLogger.info('Refining itinerary with prompt: $prompt');

      // Execute through circuit breaker for fault tolerance
      yield* _circuitBreaker.execute(() async* {
        final request = AIAgentRequest(
          prompt: prompt,
          type: AIRequestType.refineItinerary,
          previousItinerary: currentItinerary,
          chatHistory: chatHistory,
        );

        yield* _orchestrator.processRequestStream(request);
      }());
    } catch (e, stackTrace) {
      AppLogger.error('Failed to refine itinerary', error: e, stackTrace: stackTrace);
      
      // Handle specific error types with appropriate recovery
      final failure = ErrorHandler.handleException(e, stackTrace);
      final errorMessage = _getErrorMessageForUser(failure);
      
      yield 'Error: $errorMessage';
    }
  }

  @override
  Future<Result<TokenUsage>> getTokenUsage() async {
    return ErrorHandler.withRetry(
      () async {
        AppLogger.debug('Getting token usage');
        
        final tokenUsage = _orchestrator.sessionTokenUsage;
        return Result.success(tokenUsage);
      },
      maxRetries: 2,
      retryIf: ErrorHandler.isRetryableError,
    ).catchError((e, stackTrace) {
      AppLogger.error('Failed to get token usage', error: e, stackTrace: stackTrace);
      final failure = ErrorHandler.handleException(e, stackTrace);
      return Result.failure(failure);
    });
  }

  @override
  Future<Result<bool>> checkServiceHealth() async {
    return ErrorHandler.withRetry(
      () async {
        AppLogger.debug('Checking AI service health');
        
        final isHealthy = await _orchestrator.checkHealth();
        return Result.success(isHealthy);
      },
      maxRetries: 1, // Only retry once for health checks
      retryIf: (error) => error is SocketException || error is TimeoutException,
    ).catchError((e, stackTrace) {
      AppLogger.error('Health check failed', error: e, stackTrace: stackTrace);
      final failure = ErrorHandler.handleException(e, stackTrace);
      return Result.failure(failure);
    });
  }

  @override
  Future<Result<void>> resetTokenUsage() async {
    try {
      AppLogger.debug('Resetting token usage');
      
      _orchestrator.resetTokenUsage();
      return const Result.success(null);
    } catch (e, stackTrace) {
      AppLogger.error('Failed to reset token usage', error: e, stackTrace: stackTrace);
      return Result.failure(Exception('Failed to reset token usage: $e'));
    }
  }

  /// Get service information for debugging
  Map<String, dynamic> getServiceInfo() {
    return _orchestrator.getServiceInfo();
  }

  /// Process request with full response (for testing)
  Future<Result<AIAgentResponse>> processFullRequest(AIAgentRequest request) {
    return _orchestrator.processRequest(request);
  }

  /// Get user-friendly error message from failure
  String _getErrorMessageForUser(dynamic failure) {
    if (failure is NetworkException) {
      return 'Network connection failed. Please check your internet connection and try again.';
    } else if (failure is AuthenticationException) {
      return 'Authentication failed. Please check your API key configuration.';
    } else if (failure is RateLimitedException) {
      return 'Rate limit exceeded. Please wait a moment before trying again.';
    } else if (failure is ServerException) {
      return 'Server error occurred. Please try again in a few minutes.';
    } else if (failure is JsonParseException) {
      return 'Invalid response format. Please try generating the itinerary again.';
    } else {
      return 'An unexpected error occurred. Please try again.';
    }
  }

  /// Validate API key configuration
  Future<Result<bool>> validateApiKey() async {
    try {
      AppLogger.debug('Validating API key configuration');
      
      // Perform a simple health check to validate authentication
      final healthResult = await checkServiceHealth();
      return healthResult.when(
        success: (isHealthy) => Result.success(isHealthy),
        failure: (failure) => Result.failure(failure),
      );
    } catch (e, stackTrace) {
      AppLogger.error('API key validation failed', error: e, stackTrace: stackTrace);
      final failure = ErrorHandler.handleException(e, stackTrace);
      return Result.failure(failure);
    }
  }

  /// Get circuit breaker statistics for monitoring
  Map<String, dynamic> getCircuitBreakerStats() {
    return _circuitBreaker.getStats();
  }

  /// Reset circuit breaker manually
  void resetCircuitBreaker() {
    _circuitBreaker.reset();
    AppLogger.info('AI Agent circuit breaker reset');
  }

  /// Execute request with comprehensive error handling and recovery
  Future<T> _executeWithErrorHandling<T>(
    Future<T> Function() operation, {
    int maxRetries = 3,
    Duration initialDelay = const Duration(seconds: 1),
  }) async {
    return ErrorHandler.withRetry(
      operation,
      maxRetries: maxRetries,
      initialDelay: initialDelay,
      retryIf: ErrorHandler.isRetryableError,
    );
  }

  /// Check if service is available and authenticated
  Future<Result<bool>> isServiceAvailable() async {
    try {
      // Check network connectivity first
      final connectivityResult = await _checkNetworkConnectivity();
      if (!connectivityResult) {
        return Result.failure(
          NetworkException('No internet connection available'),
        );
      }

      // Check service health
      return await checkServiceHealth();
    } catch (e, stackTrace) {
      AppLogger.error('Service availability check failed', error: e, stackTrace: stackTrace);
      final failure = ErrorHandler.handleException(e, stackTrace);
      return Result.failure(failure);
    }
  }

  /// Check network connectivity
  Future<bool> _checkNetworkConnectivity() async {
    try {
      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (e) {
      AppLogger.warning('Network connectivity check failed: $e');
      return false;
    }
  }

  /// Dispose resources
  Future<void> dispose() async {
    try {
      _httpClient.close();
      await _orchestrator.dispose();
      AppLogger.debug('AI Agent Repository disposed');
    } catch (e) {
      AppLogger.error('Error disposing AI Agent Repository: $e');
    }
  }
}