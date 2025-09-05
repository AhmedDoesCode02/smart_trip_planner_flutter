import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import '../../core/utils/logger.dart';
import '../../core/errors/exceptions.dart';
import 'connectivity_service.dart';
import 'offline_manager.dart';

/// Network service that handles HTTP requests with offline support
class NetworkService {
  NetworkService({
    Dio? httpClient,
    ConnectivityService? connectivityService,
    OfflineManager? offlineManager,
  }) : _httpClient = httpClient ?? _createDefaultHttpClient(),
       _connectivityService = connectivityService ?? ConnectivityService(),
       _offlineManager = offlineManager ?? OfflineManager();

  final Dio _httpClient;
  final ConnectivityService _connectivityService;
  final OfflineManager _offlineManager;

  /// Create default HTTP client with network-aware configuration
  static Dio _createDefaultHttpClient() {
    final dio = Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 60),
      sendTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'User-Agent': 'TripsApp/1.0.0',
      },
    ));

    // Add network-aware interceptor
    dio.interceptors.add(NetworkInterceptor());

    return dio;
  }

  /// Initialize network service
  Future<void> initialize() async {
    try {
      AppLogger.info('Initializing network service');
      
      await _connectivityService.initialize();
      await _offlineManager.initialize();
      
      AppLogger.info('Network service initialized');
    } catch (error) {
      AppLogger.error('Failed to initialize network service: $error');
      rethrow;
    }
  }

  /// Make HTTP request with offline support
  Future<Response<T>> request<T>(
    String path, {
    String method = 'GET',
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    bool cacheResponse = false,
    Duration? cacheTtl,
    bool allowOffline = true,
  }) async {
    final cacheKey = _generateCacheKey(method, path, queryParameters);
    
    // Check if offline and return cached data if available
    if (_offlineManager.isOfflineMode && allowOffline) {
      final cachedResponse = _offlineManager.getCachedData<Map<String, dynamic>>(cacheKey);
      if (cachedResponse != null) {
        AppLogger.debug('Returning cached response for: $path');
        return Response<T>(
          data: cachedResponse['data'] as T,
          statusCode: 200,
          requestOptions: RequestOptions(path: path),
        );
      } else {
        throw NetworkException('No internet connection and no cached data available');
      }
    }

    // Check connectivity before making request
    if (!_connectivityService.isOnline) {
      if (allowOffline) {
        // Queue request for later execution
        await _queueRequestForLater(method, path, data, queryParameters, options);
        throw NetworkException('No internet connection. Request queued for when connection is restored.');
      } else {
        throw NetworkException('No internet connection available');
      }
    }

    try {
      AppLogger.debug('Making $method request to: $path');
      
      final response = await _httpClient.request<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: (options ?? Options()).copyWith(method: method),
      );

      // Cache successful responses if requested
      if (cacheResponse && response.statusCode == 200) {
        await _offlineManager.cacheData(
          cacheKey,
          {
            'data': response.data,
            'statusCode': response.statusCode,
            'headers': response.headers.map,
          },
          ttl: cacheTtl,
        );
      }

      return response;
    } catch (error) {
      AppLogger.error('Network request failed: $error');
      
      // Try to return cached data on error if allowed
      if (allowOffline) {
        final cachedResponse = _offlineManager.getCachedData<Map<String, dynamic>>(cacheKey);
        if (cachedResponse != null) {
          AppLogger.info('Returning cached response due to network error');
          return Response<T>(
            data: cachedResponse['data'] as T,
            statusCode: 200,
            requestOptions: RequestOptions(path: path),
          );
        }
      }
      
      rethrow;
    }
  }

  /// Make GET request
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    bool cacheResponse = true,
    Duration? cacheTtl = const Duration(hours: 1),
  }) {
    return request<T>(
      path,
      method: 'GET',
      queryParameters: queryParameters,
      options: options,
      cacheResponse: cacheResponse,
      cacheTtl: cacheTtl,
    );
  }

  /// Make POST request
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    bool allowOffline = true,
  }) {
    return request<T>(
      path,
      method: 'POST',
      data: data,
      queryParameters: queryParameters,
      options: options,
      allowOffline: allowOffline,
    );
  }

  /// Make PUT request
  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    bool allowOffline = true,
  }) {
    return request<T>(
      path,
      method: 'PUT',
      data: data,
      queryParameters: queryParameters,
      options: options,
      allowOffline: allowOffline,
    );
  }

  /// Make DELETE request
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    bool allowOffline = true,
  }) {
    return request<T>(
      path,
      method: 'DELETE',
      data: data,
      queryParameters: queryParameters,
      options: options,
      allowOffline: allowOffline,
    );
  }

  /// Stream data with offline support
  Stream<T> stream<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async* {
    if (_offlineManager.isOfflineMode) {
      throw NetworkException('Streaming not available in offline mode');
    }

    if (!_connectivityService.isOnline) {
      throw NetworkException('No internet connection for streaming');
    }

    try {
      final response = await _httpClient.get<ResponseBody>(
        path,
        queryParameters: queryParameters,
        options: (options ?? Options()).copyWith(
          responseType: ResponseType.stream,
        ),
      );

      await for (final chunk in response.data!.stream) {
        yield chunk as T;
      }
    } catch (error) {
      AppLogger.error('Streaming request failed: $error');
      rethrow;
    }
  }

  /// Queue request for execution when connectivity is restored
  Future<void> _queueRequestForLater(
    String method,
    String path,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  ) async {
    final requestId = DateTime.now().millisecondsSinceEpoch.toString();
    
    final action = OfflineAction(
      id: requestId,
      type: 'http_request',
      data: {
        'method': method,
        'path': path,
        'data': data,
        'queryParameters': queryParameters,
        'options': options?.toJson(),
      },
    );

    await _offlineManager.addPendingAction(action);
    AppLogger.debug('Queued request for later: $method $path');
  }

  /// Generate cache key for request
  String _generateCacheKey(
    String method,
    String path,
    Map<String, dynamic>? queryParameters,
  ) {
    final buffer = StringBuffer();
    buffer.write('${method.toUpperCase()}_$path');
    
    if (queryParameters != null && queryParameters.isNotEmpty) {
      final sortedParams = Map.fromEntries(
        queryParameters.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
      );
      buffer.write('_${sortedParams.toString()}');
    }
    
    return buffer.toString().hashCode.toString();
  }

  /// Check if network is available
  bool get isNetworkAvailable => _connectivityService.isOnline;

  /// Check if in offline mode
  bool get isOfflineMode => _offlineManager.isOfflineMode;

  /// Get connectivity service
  ConnectivityService get connectivityService => _connectivityService;

  /// Get offline manager
  OfflineManager get offlineManager => _offlineManager;

  /// Get network statistics
  Map<String, dynamic> getStats() {
    return {
      'connectivity': _connectivityService.getStats(),
      'offline': _offlineManager.getStats(),
    };
  }

  /// Dispose resources
  Future<void> dispose() async {
    try {
      AppLogger.debug('Disposing network service');
      
      _httpClient.close();
      await _connectivityService.dispose();
      await _offlineManager.dispose();
      
      AppLogger.debug('Network service disposed');
    } catch (error) {
      AppLogger.error('Error disposing network service: $error');
    }
  }
}

/// Dio interceptor for network-aware requests
class NetworkInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    AppLogger.debug('Network request: ${options.method} ${options.path}');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    AppLogger.debug('Network response: ${response.statusCode} ${response.requestOptions.path}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    AppLogger.warning('Network error: ${err.type} ${err.requestOptions.path}');
    
    // Convert network errors to appropriate exceptions
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout) {
      handler.reject(DioException(
        requestOptions: err.requestOptions,
        error: NetworkException('Request timeout. Please check your connection.'),
        type: err.type,
      ));
    } else if (err.type == DioExceptionType.connectionError) {
      handler.reject(DioException(
        requestOptions: err.requestOptions,
        error: NetworkException('Connection failed. Please check your internet connection.'),
        type: err.type,
      ));
    } else {
      handler.next(err);
    }
  }
}

/// Network request configuration
class NetworkConfig {
  const NetworkConfig({
    this.baseUrl = '',
    this.connectTimeout = const Duration(seconds: 30),
    this.receiveTimeout = const Duration(seconds: 60),
    this.sendTimeout = const Duration(seconds: 30),
    this.retryAttempts = 3,
    this.retryDelay = const Duration(seconds: 1),
    this.cacheEnabled = true,
    this.defaultCacheTtl = const Duration(hours: 1),
  });

  final String baseUrl;
  final Duration connectTimeout;
  final Duration receiveTimeout;
  final Duration sendTimeout;
  final int retryAttempts;
  final Duration retryDelay;
  final bool cacheEnabled;
  final Duration defaultCacheTtl;
}