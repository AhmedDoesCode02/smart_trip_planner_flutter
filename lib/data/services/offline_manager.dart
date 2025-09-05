import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/utils/logger.dart';
import '../../domain/entities/entities.dart';
import 'connectivity_service.dart';

/// Manager for offline functionality and data caching
class OfflineManager {
  OfflineManager({
    ConnectivityService? connectivityService,
    SharedPreferences? preferences,
  }) : _connectivityService = connectivityService ?? ConnectivityService(),
       _preferences = preferences;

  final ConnectivityService _connectivityService;
  SharedPreferences? _preferences;
  
  StreamSubscription<ConnectivityStatus>? _connectivitySubscription;
  final StreamController<OfflineMode> _modeController = 
      StreamController<OfflineMode>.broadcast();
  
  OfflineMode _currentMode = OfflineMode.auto;
  final Map<String, CachedData> _cache = {};
  final List<OfflineAction> _pendingActions = [];

  /// Current offline mode
  OfflineMode get currentMode => _currentMode;

  /// Stream of offline mode changes
  Stream<OfflineMode> get modeStream => _modeController.stream;

  /// Whether currently in offline mode
  bool get isOfflineMode => _currentMode == OfflineMode.offline || 
      (_currentMode == OfflineMode.auto && !_connectivityService.isOnline);

  /// Number of cached items
  int get cacheSize => _cache.length;

  /// Number of pending offline actions
  int get pendingActionsCount => _pendingActions.length;

  /// Initialize offline manager
  Future<void> initialize() async {
    try {
      AppLogger.info('Initializing offline manager');
      
      // Initialize shared preferences
      _preferences ??= await SharedPreferences.getInstance();
      
      // Load saved offline mode
      await _loadOfflineMode();
      
      // Load cached data
      await _loadCachedData();
      
      // Load pending actions
      await _loadPendingActions();
      
      // Listen to connectivity changes
      _connectivitySubscription = _connectivityService.statusStream.listen(
        _onConnectivityChanged,
        onError: (error) {
          AppLogger.error('Offline manager connectivity error: $error');
        },
      );
      
      AppLogger.info('Offline manager initialized');
    } catch (error) {
      AppLogger.error('Failed to initialize offline manager: $error');
      rethrow;
    }
  }

  /// Handle connectivity changes
  void _onConnectivityChanged(ConnectivityStatus status) {
    AppLogger.debug('Offline manager received connectivity change: $status');
    
    if (status == ConnectivityStatus.connected && _currentMode == OfflineMode.auto) {
      _processPendingActions();
    }
    
    // Notify mode change if in auto mode
    if (_currentMode == OfflineMode.auto) {
      _modeController.add(_currentMode);
    }
  }

  /// Set offline mode
  Future<void> setOfflineMode(OfflineMode mode) async {
    if (_currentMode != mode) {
      AppLogger.info('Changing offline mode: $_currentMode -> $mode');
      
      _currentMode = mode;
      await _saveOfflineMode();
      
      // Process pending actions if switching to online
      if (mode == OfflineMode.online || 
          (mode == OfflineMode.auto && _connectivityService.isOnline)) {
        _processPendingActions();
      }
      
      _modeController.add(mode);
    }
  }

  /// Cache data for offline access
  Future<void> cacheData(String key, dynamic data, {Duration? ttl}) async {
    try {
      final cachedData = CachedData(
        key: key,
        data: data,
        cachedAt: DateTime.now(),
        ttl: ttl,
      );
      
      _cache[key] = cachedData;
      await _saveCachedData();
      
      AppLogger.debug('Cached data: $key');
    } catch (error) {
      AppLogger.error('Failed to cache data: $error');
    }
  }

  /// Get cached data
  T? getCachedData<T>(String key) {
    try {
      final cachedData = _cache[key];
      if (cachedData == null) return null;
      
      // Check if data has expired
      if (cachedData.isExpired) {
        _cache.remove(key);
        _saveCachedData();
        return null;
      }
      
      AppLogger.debug('Retrieved cached data: $key');
      return cachedData.data as T?;
    } catch (error) {
      AppLogger.error('Failed to get cached data: $error');
      return null;
    }
  }

  /// Remove cached data
  Future<void> removeCachedData(String key) async {
    try {
      _cache.remove(key);
      await _saveCachedData();
      AppLogger.debug('Removed cached data: $key');
    } catch (error) {
      AppLogger.error('Failed to remove cached data: $error');
    }
  }

  /// Clear all cached data
  Future<void> clearCache() async {
    try {
      _cache.clear();
      await _saveCachedData();
      AppLogger.info('Cleared all cached data');
    } catch (error) {
      AppLogger.error('Failed to clear cache: $error');
    }
  }

  /// Add action to be executed when online
  Future<void> addPendingAction(OfflineAction action) async {
    try {
      _pendingActions.add(action);
      await _savePendingActions();
      
      AppLogger.debug('Added pending action: ${action.id}');
      
      // Execute immediately if online
      if (!isOfflineMode) {
        _processPendingActions();
      }
    } catch (error) {
      AppLogger.error('Failed to add pending action: $error');
    }
  }

  /// Process all pending actions
  Future<void> _processPendingActions() async {
    if (_pendingActions.isEmpty || isOfflineMode) return;
    
    AppLogger.info('Processing ${_pendingActions.length} pending actions');
    
    final actions = List<OfflineAction>.from(_pendingActions);
    _pendingActions.clear();
    
    for (final action in actions) {
      try {
        AppLogger.debug('Processing pending action: ${action.id}');
        await action.execute();
      } catch (error) {
        AppLogger.error('Failed to process pending action ${action.id}: $error');
        
        // Re-add to queue if it should be retried
        if (action.shouldRetry()) {
          action.incrementRetry();
          _pendingActions.add(action);
        }
      }
    }
    
    await _savePendingActions();
  }

  /// Clear all pending actions
  Future<void> clearPendingActions() async {
    try {
      _pendingActions.clear();
      await _savePendingActions();
      AppLogger.info('Cleared all pending actions');
    } catch (error) {
      AppLogger.error('Failed to clear pending actions: $error');
    }
  }

  /// Get offline statistics
  Map<String, dynamic> getStats() {
    final expiredCount = _cache.values.where((data) => data.isExpired).length;
    final validCount = _cache.length - expiredCount;
    
    return {
      'currentMode': _currentMode.name,
      'isOfflineMode': isOfflineMode,
      'cacheSize': _cache.length,
      'validCacheItems': validCount,
      'expiredCacheItems': expiredCount,
      'pendingActionsCount': _pendingActions.length,
      'connectivityStatus': _connectivityService.currentStatus.name,
    };
  }

  /// Load offline mode from preferences
  Future<void> _loadOfflineMode() async {
    try {
      final modeIndex = _preferences?.getInt('offline_mode') ?? 0;
      _currentMode = OfflineMode.values[modeIndex];
      AppLogger.debug('Loaded offline mode: $_currentMode');
    } catch (error) {
      AppLogger.warning('Failed to load offline mode, using default: $error');
      _currentMode = OfflineMode.auto;
    }
  }

  /// Save offline mode to preferences
  Future<void> _saveOfflineMode() async {
    try {
      await _preferences?.setInt('offline_mode', _currentMode.index);
    } catch (error) {
      AppLogger.error('Failed to save offline mode: $error');
    }
  }

  /// Load cached data from preferences
  Future<void> _loadCachedData() async {
    try {
      final cachedJson = _preferences?.getString('cached_data');
      if (cachedJson != null) {
        final Map<String, dynamic> data = jsonDecode(cachedJson);
        
        for (final entry in data.entries) {
          try {
            final cachedData = CachedData.fromJson(entry.value);
            if (!cachedData.isExpired) {
              _cache[entry.key] = cachedData;
            }
          } catch (e) {
            AppLogger.warning('Failed to load cached item ${entry.key}: $e');
          }
        }
        
        AppLogger.debug('Loaded ${_cache.length} cached items');
      }
    } catch (error) {
      AppLogger.error('Failed to load cached data: $error');
    }
  }

  /// Save cached data to preferences
  Future<void> _saveCachedData() async {
    try {
      final data = <String, dynamic>{};
      
      for (final entry in _cache.entries) {
        if (!entry.value.isExpired) {
          data[entry.key] = entry.value.toJson();
        }
      }
      
      final cachedJson = jsonEncode(data);
      await _preferences?.setString('cached_data', cachedJson);
    } catch (error) {
      AppLogger.error('Failed to save cached data: $error');
    }
  }

  /// Load pending actions from preferences
  Future<void> _loadPendingActions() async {
    try {
      final actionsJson = _preferences?.getString('pending_actions');
      if (actionsJson != null) {
        final List<dynamic> data = jsonDecode(actionsJson);
        
        for (final actionData in data) {
          try {
            final action = OfflineAction.fromJson(actionData);
            if (!action.isExpired) {
              _pendingActions.add(action);
            }
          } catch (e) {
            AppLogger.warning('Failed to load pending action: $e');
          }
        }
        
        AppLogger.debug('Loaded ${_pendingActions.length} pending actions');
      }
    } catch (error) {
      AppLogger.error('Failed to load pending actions: $error');
    }
  }

  /// Save pending actions to preferences
  Future<void> _savePendingActions() async {
    try {
      final data = _pendingActions
          .where((action) => !action.isExpired)
          .map((action) => action.toJson())
          .toList();
      
      final actionsJson = jsonEncode(data);
      await _preferences?.setString('pending_actions', actionsJson);
    } catch (error) {
      AppLogger.error('Failed to save pending actions: $error');
    }
  }

  /// Dispose resources
  Future<void> dispose() async {
    try {
      AppLogger.debug('Disposing offline manager');
      
      await _connectivitySubscription?.cancel();
      await _modeController.close();
      
      AppLogger.debug('Offline manager disposed');
    } catch (error) {
      AppLogger.error('Error disposing offline manager: $error');
    }
  }
}

/// Offline mode enumeration
enum OfflineMode {
  auto,    // Automatically switch based on connectivity
  online,  // Force online mode
  offline, // Force offline mode
}

/// Represents cached data with expiration
class CachedData {
  CachedData({
    required this.key,
    required this.data,
    required this.cachedAt,
    this.ttl,
  });

  final String key;
  final dynamic data;
  final DateTime cachedAt;
  final Duration? ttl;

  /// Whether the cached data has expired
  bool get isExpired {
    if (ttl == null) return false;
    return DateTime.now().difference(cachedAt) > ttl!;
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'key': key,
      'data': data,
      'cachedAt': cachedAt.toIso8601String(),
      'ttl': ttl?.inMilliseconds,
    };
  }

  /// Create from JSON
  factory CachedData.fromJson(Map<String, dynamic> json) {
    return CachedData(
      key: json['key'] as String,
      data: json['data'],
      cachedAt: DateTime.parse(json['cachedAt'] as String),
      ttl: json['ttl'] != null 
          ? Duration(milliseconds: json['ttl'] as int)
          : null,
    );
  }
}

/// Represents an action to be executed when online
class OfflineAction {
  OfflineAction({
    required this.id,
    required this.type,
    required this.data,
    this.maxRetries = 3,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  final String id;
  final String type;
  final Map<String, dynamic> data;
  final int maxRetries;
  final DateTime createdAt;
  
  int _retryCount = 0;

  /// Execute the action (to be implemented by specific action types)
  Future<void> execute() async {
    // This would be implemented by specific action handlers
    throw UnimplementedError('Action execution not implemented for type: $type');
  }

  /// Whether this action should be retried
  bool shouldRetry() {
    return _retryCount < maxRetries;
  }

  /// Increment retry count
  void incrementRetry() {
    _retryCount++;
  }

  /// Get current retry count
  int get retryCount => _retryCount;

  /// Check if action has expired (older than 24 hours)
  bool get isExpired {
    return DateTime.now().difference(createdAt).inHours > 24;
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'data': data,
      'maxRetries': maxRetries,
      'createdAt': createdAt.toIso8601String(),
      'retryCount': _retryCount,
    };
  }

  /// Create from JSON
  factory OfflineAction.fromJson(Map<String, dynamic> json) {
    final action = OfflineAction(
      id: json['id'] as String,
      type: json['type'] as String,
      data: Map<String, dynamic>.from(json['data'] as Map),
      maxRetries: json['maxRetries'] as int? ?? 3,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
    action._retryCount = json['retryCount'] as int? ?? 0;
    return action;
  }
}

/// Extension methods for OfflineMode
extension OfflineModeExtension on OfflineMode {
  /// Get user-friendly description
  String get description {
    switch (this) {
      case OfflineMode.auto:
        return 'Automatic (based on connection)';
      case OfflineMode.online:
        return 'Always online';
      case OfflineMode.offline:
        return 'Always offline';
    }
  }

  /// Get icon name for UI
  String get iconName {
    switch (this) {
      case OfflineMode.auto:
        return 'sync';
      case OfflineMode.online:
        return 'cloud';
      case OfflineMode.offline:
        return 'cloud_off';
    }
  }
}