import '../../core/utils/result.dart';
import '../../data/services/connectivity_service.dart';
import '../../data/services/offline_manager.dart';

/// Repository interface for network and offline functionality
abstract class NetworkRepository {
  /// Initialize the network repository
  Future<Result<void>> initialize();

  /// Stream of connectivity status changes
  Stream<ConnectivityStatus> get connectivityStream;

  /// Current connectivity status
  ConnectivityStatus get currentConnectivityStatus;

  /// Whether device is currently online
  bool get isOnline;

  /// Whether device is currently offline
  bool get isOffline;

  /// Stream of offline mode changes
  Stream<OfflineMode> get offlineModeStream;

  /// Current offline mode setting
  OfflineMode get currentOfflineMode;

  /// Whether currently in offline mode
  bool get isOfflineMode;

  /// Check current connectivity status
  Future<Result<ConnectivityStatus>> checkConnectivity();

  /// Set offline mode
  Future<Result<void>> setOfflineMode(OfflineMode mode);

  /// Enable offline mode
  Future<Result<void>> enableOfflineMode();

  /// Enable online mode
  Future<Result<void>> enableOnlineMode();

  /// Enable automatic mode (based on connectivity)
  Future<Result<void>> enableAutoMode();

  /// Cache data for offline access
  Future<Result<void>> cacheData(String key, dynamic data, {Duration? ttl});

  /// Get cached data
  T? getCachedData<T>(String key);

  /// Clear all cached data
  Future<Result<void>> clearCache();

  /// Check if cached data is stale
  Future<Result<bool>> isDataStale(String key, Duration maxAge);

  /// Queue an action to be executed when online
  Future<Result<void>> queueOfflineAction(
    String actionId,
    String actionType,
    Map<String, dynamic> data,
  );

  /// Number of pending offline actions
  int get pendingActionsCount;

  /// Clear all pending actions
  Future<Result<void>> clearPendingActions();

  /// Test internet connection with a simple request
  Future<Result<bool>> testInternetConnection();

  /// Get duration since last connected
  Future<Result<Duration?>> getLastConnectedDuration();

  /// Get duration since last disconnected
  Future<Result<Duration?>> getLastDisconnectedDuration();

  /// Preload data for offline access
  Future<Result<void>> preloadData(List<String> urls);

  /// Sync pending data when online
  Future<Result<void>> syncPendingData();

  /// Get network statistics
  Map<String, dynamic> getNetworkStats();

  /// Dispose resources
  Future<void> dispose();
}