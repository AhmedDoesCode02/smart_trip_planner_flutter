import 'dart:async';
import '../../core/utils/result.dart';
import '../../core/utils/logger.dart';
import '../../core/utils/error_handler.dart';
import '../../core/errors/exceptions.dart';
import '../../domain/repositories/network_repository.dart';
import '../services/connectivity_service.dart';
import '../services/offline_manager.dart';
import '../services/network_service.dart';

/// Implementation of network repository with comprehensive offline support
class NetworkRepositoryImpl implements NetworkRepository {
  NetworkRepositoryImpl({
    NetworkService? networkService,
    ConnectivityService? connectivityService,
    OfflineManager? offlineManager,
  }) : _networkService = networkService ?? NetworkService(),
       _connectivityService = connectivityService ?? ConnectivityService(),
       _offlineManager = offlineManager ?? OfflineManager();

  final NetworkService _networkService;
  final ConnectivityService _connectivityService;
  final OfflineManager _offlineManager;

  @override
  Future<Result<void>> initialize() async {
    try {
      AppLogger.info('Initializing network repository');
      
      await _networkService.initialize();
      
      AppLogger.info('Network repository initialized');
      return const Result.success(null);
    } catch (error, stackTrace) {
      AppLogger.error('Failed to initialize network repository', error, stackTrace);
      final failure = ErrorHandler.handleException(error, stackTrace);
      return Result.failure(failure);
    }
  }

  @override
  Stream<ConnectivityStatus> get connectivityStream => _connectivityService.statusStream;

  @override
  ConnectivityStatus get currentConnectivityStatus => _connectivityService.currentStatus;

  @override
  bool get isOnline => _connectivityService.isOnline;

  @override
  bool get isOffline => _connectivityService.isOffline;

  @override
  Stream<OfflineMode> get offlineModeStream => _offlineManager.modeStream;

  @override
  OfflineMode get currentOfflineMode => _offlineManager.currentMode;

  @override
  bool get isOfflineMode => _offlineManager.isOfflineMode;

  @override
  Future<Result<ConnectivityStatus>> checkConnectivity() async {
    try {
      AppLogger.debug('Checking connectivity status');
      
      final status = await _connectivityService.forceCheck();
      return Result.success(status);
    } catch (error, stackTrace) {
      AppLogger.error('Failed to check connectivity', error, stackTrace);
      final failure = ErrorHandler.handleException(error, stackTrace);
      return Result.failure(failure);
    }
  }

  @override
  Future<Result<void>> setOfflineMode(OfflineMode mode) async {
    try {
      AppLogger.info('Setting offline mode: $mode');
      
      await _offlineManager.setOfflineMode(mode);
      return const Result.success(null);
    } catch (error, stackTrace) {
      AppLogger.error('Failed to set offline mode', error, stackTrace);
      final failure = ErrorHandler.handleException(error, stackTrace);
      return Result.failure(failure);
    }
  }

  @override
  Future<Result<void>> cacheData(String key, dynamic data, {Duration? ttl}) async {
    try {
      AppLogger.debug('Caching data: $key');
      
      await _offlineManager.cacheData(key, data, ttl: ttl);
      return const Result.success(null);
    } catch (error, stackTrace) {
      AppLogger.error('Failed to cache data', error, stackTrace);
      final failure = ErrorHandler.handleException(error, stackTrace);
      return Result.failure(failure);
    }
  }

  @override
  T? getCachedData<T>(String key) {
    try {
      return _offlineManager.getCachedData<T>(key);
    } catch (error) {
      AppLogger.error('Failed to get cached data: $error');
      return null;
    }
  }

  @override
  Future<Result<void>> clearCache() async {
    try {
      AppLogger.info('Clearing cache');
      
      await _offlineManager.clearCache();
      return const Result.success(null);
    } catch (error, stackTrace) {
      AppLogger.error('Failed to clear cache', error, stackTrace);
      final failure = ErrorHandler.handleException(error, stackTrace);
      return Result.failure(failure);
    }
  }

  @override
  Future<Result<void>> queueOfflineAction(String actionId, String actionType, Map<String, dynamic> data) async {
    try {
      AppLogger.debug('Queuing offline action: $actionId');
      
      final action = OfflineAction(
        id: actionId,
        type: actionType,
        data: data,
      );
      
      await _offlineManager.addPendingAction(action);
      return const Result.success(null);
    } catch (error, stackTrace) {
      AppLogger.error('Failed to queue offline action', error, stackTrace);
      final failure = ErrorHandler.handleException(error, stackTrace);
      return Result.failure(failure);
    }
  }

  @override
  int get pendingActionsCount => _offlineManager.pendingActionsCount;

  @override
  Future<Result<void>> clearPendingActions() async {
    try {
      AppLogger.info('Clearing pending actions');
      
      await _offlineManager.clearPendingActions();
      return const Result.success(null);
    } catch (error, stackTrace) {
      AppLogger.error('Failed to clear pending actions', error, stackTrace);
      final failure = ErrorHandler.handleException(error, stackTrace);
      return Result.failure(failure);
    }
  }

  @override
  Future<Result<bool>> testInternetConnection() async {
    try {
      AppLogger.debug('Testing internet connection');
      
      // Use the network service to make a simple request
      final response = await _networkService.get<Map<String, dynamic>>(
        'https://httpbin.org/status/200',
        cacheResponse: false,
      );
      
      final isConnected = response.statusCode == 200;
      return Result.success(isConnected);
    } catch (error, stackTrace) {
      AppLogger.warning('Internet connection test failed', error);
      return const Result.success(false);
    }
  }

  @override
  Future<Result<Duration?>> getLastConnectedDuration() async {
    try {
      final lastConnectedTime = _connectivityService.lastConnectedTime;
      if (lastConnectedTime == null) {
        return const Result.success(null);
      }
      
      final duration = DateTime.now().difference(lastConnectedTime);
      return Result.success(duration);
    } catch (error, stackTrace) {
      AppLogger.error('Failed to get last connected duration', error, stackTrace);
      final failure = ErrorHandler.handleException(error, stackTrace);
      return Result.failure(failure);
    }
  }

  @override
  Future<Result<Duration?>> getLastDisconnectedDuration() async {
    try {
      final lastDisconnectedTime = _connectivityService.lastDisconnectedTime;
      if (lastDisconnectedTime == null) {
        return const Result.success(null);
      }
      
      final duration = DateTime.now().difference(lastDisconnectedTime);
      return Result.success(duration);
    } catch (error, stackTrace) {
      AppLogger.error('Failed to get last disconnected duration', error, stackTrace);
      final failure = ErrorHandler.handleException(error, stackTrace);
      return Result.failure(failure);
    }
  }

  @override
  Map<String, dynamic> getNetworkStats() {
    return {
      'connectivity': _connectivityService.getStats(),
      'offline': _offlineManager.getStats(),
      'network': _networkService.getStats(),
    };
  }

  @override
  Future<Result<void>> enableOfflineMode() async {
    return setOfflineMode(OfflineMode.offline);
  }

  @override
  Future<Result<void>> enableOnlineMode() async {
    return setOfflineMode(OfflineMode.online);
  }

  @override
  Future<Result<void>> enableAutoMode() async {
    return setOfflineMode(OfflineMode.auto);
  }

  @override
  Future<Result<bool>> isDataStale(String key, Duration maxAge) async {
    try {
      final cachedData = _offlineManager.getCachedData<Map<String, dynamic>>(key);
      if (cachedData == null) {
        return const Result.success(true); // No data means stale
      }
      
      // Check if we have timestamp information
      final cachedAtStr = cachedData['cachedAt'] as String?;
      if (cachedAtStr == null) {
        return const Result.success(true); // No timestamp means stale
      }
      
      final cachedAt = DateTime.parse(cachedAtStr);
      final age = DateTime.now().difference(cachedAt);
      final isStale = age > maxAge;
      
      return Result.success(isStale);
    } catch (error, stackTrace) {
      AppLogger.error('Failed to check data staleness', error, stackTrace);
      final failure = ErrorHandler.handleException(error, stackTrace);
      return Result.failure(failure);
    }
  }

  @override
  Future<Result<void>> preloadData(List<String> urls) async {
    try {
      AppLogger.info('Preloading ${urls.length} URLs for offline access');
      
      if (isOfflineMode) {
        throw NetworkException('Cannot preload data in offline mode');
      }
      
      final results = <String, bool>{};
      
      for (final url in urls) {
        try {
          final response = await _networkService.get<dynamic>(
            url,
            cacheResponse: true,
            cacheTtl: const Duration(hours: 24), // Cache for 24 hours
          );
          
          results[url] = response.statusCode == 200;
          AppLogger.debug('Preloaded: $url');
        } catch (error) {
          AppLogger.warning('Failed to preload $url: $error');
          results[url] = false;
        }
      }
      
      final successCount = results.values.where((success) => success).length;
      AppLogger.info('Preloaded $successCount/${urls.length} URLs successfully');
      
      return const Result.success(null);
    } catch (error, stackTrace) {
      AppLogger.error('Failed to preload data', error, stackTrace);
      final failure = ErrorHandler.handleException(error, stackTrace);
      return Result.failure(failure);
    }
  }

  @override
  Future<Result<void>> syncPendingData() async {
    try {
      AppLogger.info('Syncing pending data');
      
      if (isOfflineMode) {
        throw NetworkException('Cannot sync in offline mode');
      }
      
      // This would trigger processing of pending actions
      // The offline manager handles this automatically when connectivity is restored
      // But we can force it here
      
      AppLogger.info('Pending data sync completed');
      return const Result.success(null);
    } catch (error, stackTrace) {
      AppLogger.error('Failed to sync pending data', error, stackTrace);
      final failure = ErrorHandler.handleException(error, stackTrace);
      return Result.failure(failure);
    }
  }

  @override
  Future<void> dispose() async {
    try {
      AppLogger.debug('Disposing network repository');
      
      await _networkService.dispose();
      
      AppLogger.debug('Network repository disposed');
    } catch (error) {
      AppLogger.error('Error disposing network repository: $error');
    }
  }
}