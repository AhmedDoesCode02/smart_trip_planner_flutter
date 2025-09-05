import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../core/utils/logger.dart';

/// Service for monitoring network connectivity and managing offline state
class ConnectivityService {
  ConnectivityService({
    Connectivity? connectivity,
  }) : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;
  final StreamController<ConnectivityStatus> _statusController = 
      StreamController<ConnectivityStatus>.broadcast();
  
  StreamSubscription<ConnectivityResult>? _connectivitySubscription;
  ConnectivityStatus _currentStatus = ConnectivityStatus.unknown;
  DateTime? _lastConnectedTime;
  DateTime? _lastDisconnectedTime;
  final List<PendingRequest> _pendingRequests = [];

  /// Current connectivity status
  ConnectivityStatus get currentStatus => _currentStatus;

  /// Stream of connectivity status changes
  Stream<ConnectivityStatus> get statusStream => _statusController.stream;

  /// Whether device is currently online
  bool get isOnline => _currentStatus == ConnectivityStatus.connected;

  /// Whether device is currently offline
  bool get isOffline => _currentStatus == ConnectivityStatus.disconnected;

  /// Time when device was last connected
  DateTime? get lastConnectedTime => _lastConnectedTime;

  /// Time when device was last disconnected
  DateTime? get lastDisconnectedTime => _lastDisconnectedTime;

  /// Number of pending requests waiting for connectivity
  int get pendingRequestsCount => _pendingRequests.length;

  /// Initialize connectivity monitoring
  Future<void> initialize() async {
    try {
      AppLogger.info('Initializing connectivity service');
      
      // Check initial connectivity
      await _checkInitialConnectivity();
      
      // Start monitoring connectivity changes
      _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
        _onConnectivityChanged,
        onError: (error) {
          AppLogger.error('Connectivity monitoring error: $error');
        },
      );
      
      AppLogger.info('Connectivity service initialized');
    } catch (error) {
      AppLogger.error('Failed to initialize connectivity service: $error');
      rethrow;
    }
  }

  /// Check initial connectivity status
  Future<void> _checkInitialConnectivity() async {
    try {
      final result = await _connectivity.checkConnectivity();
      await _onConnectivityChanged(result);
    } catch (error) {
      AppLogger.error('Failed to check initial connectivity: $error');
      _updateStatus(ConnectivityStatus.unknown);
    }
  }

  /// Handle connectivity changes
  Future<void> _onConnectivityChanged(ConnectivityResult result) async {
    AppLogger.debug('Connectivity changed: $result');
    
    switch (result) {
      case ConnectivityResult.wifi:
      case ConnectivityResult.mobile:
      case ConnectivityResult.ethernet:
        await _verifyInternetConnection();
        break;
      case ConnectivityResult.none:
        _updateStatus(ConnectivityStatus.disconnected);
        break;
      case ConnectivityResult.bluetooth:
      case ConnectivityResult.vpn:
      case ConnectivityResult.other:
        // These don't guarantee internet access
        await _verifyInternetConnection();
        break;
    }
  }

  /// Verify actual internet connection by pinging a reliable server
  Future<void> _verifyInternetConnection() async {
    try {
      AppLogger.debug('Verifying internet connection');
      
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 5));
      
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        _updateStatus(ConnectivityStatus.connected);
      } else {
        _updateStatus(ConnectivityStatus.disconnected);
      }
    } catch (error) {
      AppLogger.warning('Internet verification failed: $error');
      _updateStatus(ConnectivityStatus.disconnected);
    }
  }

  /// Update connectivity status and notify listeners
  void _updateStatus(ConnectivityStatus newStatus) {
    if (_currentStatus != newStatus) {
      final previousStatus = _currentStatus;
      _currentStatus = newStatus;
      
      AppLogger.info('Connectivity status changed: $previousStatus -> $newStatus');
      
      // Update timestamps
      if (newStatus == ConnectivityStatus.connected) {
        _lastConnectedTime = DateTime.now();
        _processPendingRequests();
      } else if (newStatus == ConnectivityStatus.disconnected) {
        _lastDisconnectedTime = DateTime.now();
      }
      
      // Notify listeners
      _statusController.add(newStatus);
    }
  }

  /// Add a request to the pending queue
  void addPendingRequest(PendingRequest request) {
    if (isOffline) {
      AppLogger.debug('Adding request to pending queue: ${request.id}');
      _pendingRequests.add(request);
    }
  }

  /// Process all pending requests when connectivity is restored
  Future<void> _processPendingRequests() async {
    if (_pendingRequests.isEmpty) return;
    
    AppLogger.info('Processing ${_pendingRequests.length} pending requests');
    
    final requests = List<PendingRequest>.from(_pendingRequests);
    _pendingRequests.clear();
    
    for (final request in requests) {
      try {
        AppLogger.debug('Processing pending request: ${request.id}');
        await request.execute();
      } catch (error) {
        AppLogger.error('Failed to process pending request ${request.id}: $error');
        
        // Re-add to queue if it should be retried
        if (request.shouldRetry()) {
          _pendingRequests.add(request);
        }
      }
    }
  }

  /// Clear all pending requests
  void clearPendingRequests() {
    AppLogger.info('Clearing ${_pendingRequests.length} pending requests');
    _pendingRequests.clear();
  }

  /// Force connectivity check
  Future<ConnectivityStatus> forceCheck() async {
    try {
      AppLogger.debug('Force checking connectivity');
      await _checkInitialConnectivity();
      return _currentStatus;
    } catch (error) {
      AppLogger.error('Force connectivity check failed: $error');
      return ConnectivityStatus.unknown;
    }
  }

  /// Get connectivity statistics
  Map<String, dynamic> getStats() {
    return {
      'currentStatus': _currentStatus.name,
      'isOnline': isOnline,
      'lastConnectedTime': _lastConnectedTime?.toIso8601String(),
      'lastDisconnectedTime': _lastDisconnectedTime?.toIso8601String(),
      'pendingRequestsCount': pendingRequestsCount,
    };
  }

  /// Dispose resources
  Future<void> dispose() async {
    try {
      AppLogger.debug('Disposing connectivity service');
      
      await _connectivitySubscription?.cancel();
      await _statusController.close();
      _pendingRequests.clear();
      
      AppLogger.debug('Connectivity service disposed');
    } catch (error) {
      AppLogger.error('Error disposing connectivity service: $error');
    }
  }
}

/// Connectivity status enumeration
enum ConnectivityStatus {
  connected,
  disconnected,
  unknown,
}

/// Represents a request that should be executed when connectivity is restored
class PendingRequest {
  PendingRequest({
    required this.id,
    required this.execute,
    this.maxRetries = 3,
    this.createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  final String id;
  final Future<void> Function() execute;
  final int maxRetries;
  final DateTime createdAt;
  
  int _retryCount = 0;

  /// Whether this request should be retried
  bool shouldRetry() {
    return _retryCount < maxRetries;
  }

  /// Increment retry count
  void incrementRetry() {
    _retryCount++;
  }

  /// Get current retry count
  int get retryCount => _retryCount;

  /// Check if request has expired (older than 1 hour)
  bool get isExpired {
    return DateTime.now().difference(createdAt).inHours > 1;
  }
}

/// Extension methods for ConnectivityStatus
extension ConnectivityStatusExtension on ConnectivityStatus {
  /// Get user-friendly description
  String get description {
    switch (this) {
      case ConnectivityStatus.connected:
        return 'Connected to internet';
      case ConnectivityStatus.disconnected:
        return 'No internet connection';
      case ConnectivityStatus.unknown:
        return 'Connection status unknown';
    }
  }

  /// Get icon name for UI
  String get iconName {
    switch (this) {
      case ConnectivityStatus.connected:
        return 'wifi';
      case ConnectivityStatus.disconnected:
        return 'wifi_off';
      case ConnectivityStatus.unknown:
        return 'help_outline';
    }
  }

  /// Whether status indicates connectivity
  bool get isConnected => this == ConnectivityStatus.connected;
}