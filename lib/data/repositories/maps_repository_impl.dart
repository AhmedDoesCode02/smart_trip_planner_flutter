import 'dart:io';
import 'dart:math';
import 'package:url_launcher/url_launcher.dart';
import '../../core/errors/failures.dart';
import '../../core/errors/exceptions.dart';
import '../../core/utils/result.dart';
import '../../core/utils/logger.dart';
import '../../core/utils/error_handler.dart';
import '../../core/utils/error_recovery.dart';
import '../../domain/repositories/maps_repository.dart';

/// Implementation of maps repository using url_launcher with platform-specific handling
class MapsRepositoryImpl implements MapsRepository {
  MapsRepositoryImpl()
      : _circuitBreaker = ErrorRecoveryManager.getCircuitBreaker('maps') ??
            ErrorRecoveryManager.registerCircuitBreaker('maps');

  final CircuitBreaker _circuitBreaker;

  @override
  Future<Result<void>> openLocation(String coordinates, String? locationName) async {
    return _executeWithErrorHandling(() async {
      AppLogger.info('Opening location: $coordinates, $locationName');
      
      // Validate coordinates format
      if (!validateCoordinates(coordinates)) {
        throw ValidationException(
          'Invalid coordinates format. Expected: latitude,longitude',
          fieldErrors: {'coordinates': 'Invalid format'},
        );
      }

      // Try multiple URL schemes with fallbacks
      final urls = _generatePlatformSpecificUrls(coordinates, locationName);
      
      for (int i = 0; i < urls.length; i++) {
        final url = urls[i];
        final uri = Uri.parse(url);
        
        try {
          AppLogger.debug('Trying maps URL ${i + 1}/${urls.length}: $url');
          
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
            AppLogger.info('Successfully opened maps with URL: $url');
            return const Result.success(null);
          }
        } catch (e) {
          AppLogger.warning('Failed to launch URL $url: $e');
          if (i == urls.length - 1) {
            // Last attempt failed
            throw NetworkException(
              'Could not launch any maps application. Please ensure you have a maps app installed.',
            );
          }
        }
      }
      
      throw NetworkException(
        'No compatible maps application found on this device.',
      );
    });
  }

  @override
  Future<bool> canLaunchMaps() async {
    try {
      AppLogger.debug('Checking maps availability');
      
      // Test with a sample coordinate (Tokyo)
      final urls = _generatePlatformSpecificUrls('35.6762,139.6503', null);
      
      // Check if any of the URLs can be launched
      for (final url in urls) {
        try {
          final uri = Uri.parse(url);
          if (await canLaunchUrl(uri)) {
            AppLogger.debug('Maps available via: $url');
            return true;
          }
        } catch (e) {
          AppLogger.debug('Cannot launch URL $url: $e');
        }
      }
      
      AppLogger.warning('No maps application available');
      return false;
    } catch (error) {
      AppLogger.error('Failed to check maps availability', error);
      return false;
    }
  }

  @override
  String generateMapsUrl(String coordinates, String? locationName) {
    final parts = coordinates.split(',');
    if (parts.length != 2) {
      throw ArgumentError('Invalid coordinates format');
    }

    final latitude = parts[0].trim();
    final longitude = parts[1].trim();
    
    // Generate platform-specific URL (default to Google Maps web)
    return _generateGoogleMapsWebUrl(latitude, longitude, locationName);
  }

  /// Generate platform-specific URLs with fallbacks
  List<String> _generatePlatformSpecificUrls(String coordinates, String? locationName) {
    final parts = coordinates.split(',');
    if (parts.length != 2) {
      throw ArgumentError('Invalid coordinates format');
    }

    final latitude = parts[0].trim();
    final longitude = parts[1].trim();
    final urls = <String>[];

    if (Platform.isIOS) {
      // iOS-specific URLs
      urls.add(_generateAppleMapsUrl(latitude, longitude, locationName));
      urls.add(_generateGoogleMapsAppUrl(latitude, longitude, locationName));
      urls.add(_generateGoogleMapsWebUrl(latitude, longitude, locationName));
    } else if (Platform.isAndroid) {
      // Android-specific URLs
      urls.add(_generateGoogleMapsAppUrl(latitude, longitude, locationName));
      urls.add(_generateGoogleMapsWebUrl(latitude, longitude, locationName));
    } else {
      // Web/Desktop fallback
      urls.add(_generateGoogleMapsWebUrl(latitude, longitude, locationName));
    }

    return urls;
  }

  /// Generate Apple Maps URL (iOS)
  String _generateAppleMapsUrl(String latitude, String longitude, String? locationName) {
    var url = 'http://maps.apple.com/?ll=$latitude,$longitude';
    
    if (locationName != null && locationName.isNotEmpty) {
      final encodedName = Uri.encodeComponent(locationName);
      url += '&q=$encodedName';
    }
    
    return url;
  }

  /// Generate Google Maps app URL
  String _generateGoogleMapsAppUrl(String latitude, String longitude, String? locationName) {
    if (Platform.isAndroid) {
      var url = 'geo:$latitude,$longitude';
      if (locationName != null && locationName.isNotEmpty) {
        final encodedName = Uri.encodeComponent(locationName);
        url += '?q=$latitude,$longitude($encodedName)';
      }
      return url;
    } else {
      // iOS Google Maps app
      var url = 'comgooglemaps://?center=$latitude,$longitude&zoom=15';
      if (locationName != null && locationName.isNotEmpty) {
        final encodedName = Uri.encodeComponent(locationName);
        url += '&q=$encodedName';
      }
      return url;
    }
  }

  /// Generate Google Maps web URL (universal fallback)
  String _generateGoogleMapsWebUrl(String latitude, String longitude, String? locationName) {
    var url = 'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';
    
    if (locationName != null && locationName.isNotEmpty) {
      final encodedName = Uri.encodeComponent(locationName);
      url = 'https://www.google.com/maps/search/?api=1&query=$encodedName&center=$latitude,$longitude';
    }
    
    return url;
  }

  @override
  bool validateCoordinates(String coordinates) {
    try {
      final parts = coordinates.split(',');
      if (parts.length != 2) return false;
      
      final latitude = double.parse(parts[0].trim());
      final longitude = double.parse(parts[1].trim());
      
      // Validate latitude range (-90 to 90)
      if (latitude < -90 || latitude > 90) return false;
      
      // Validate longitude range (-180 to 180)
      if (longitude < -180 || longitude > 180) return false;
      
      return true;
    } catch (error) {
      AppLogger.warning('Invalid coordinates format: $coordinates');
      return false;
    }
  }

  /// Execute operation with comprehensive error handling
  Future<Result<T>> _executeWithErrorHandling<T>(
    Future<T> Function() operation,
  ) async {
    try {
      final result = await _circuitBreaker.execute(operation);
      return result;
    } catch (error, stackTrace) {
      AppLogger.error('Maps operation failed', error, stackTrace);
      final failure = ErrorHandler.handleException(error, stackTrace);
      return Result.failure(failure);
    }
  }

  /// Format coordinates for display
  String formatCoordinates(String coordinates) {
    if (!validateCoordinates(coordinates)) {
      return coordinates;
    }

    final parts = coordinates.split(',');
    final latitude = double.parse(parts[0].trim());
    final longitude = double.parse(parts[1].trim());

    final latDirection = latitude >= 0 ? 'N' : 'S';
    final lonDirection = longitude >= 0 ? 'E' : 'W';

    return '${latitude.abs().toStringAsFixed(6)}°$latDirection, ${longitude.abs().toStringAsFixed(6)}°$lonDirection';
  }

  /// Get distance between two coordinates (Haversine formula)
  double calculateDistance(String coordinates1, String coordinates2) {
    if (!validateCoordinates(coordinates1) || !validateCoordinates(coordinates2)) {
      throw ArgumentError('Invalid coordinates format');
    }

    final parts1 = coordinates1.split(',');
    final parts2 = coordinates2.split(',');

    final lat1 = double.parse(parts1[0].trim()) * (3.14159 / 180);
    final lon1 = double.parse(parts1[1].trim()) * (3.14159 / 180);
    final lat2 = double.parse(parts2[0].trim()) * (3.14159 / 180);
    final lon2 = double.parse(parts2[1].trim()) * (3.14159 / 180);

    const earthRadius = 6371; // Earth's radius in kilometers

    final dLat = lat2 - lat1;
    final dLon = lon2 - lon1;

    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1) * cos(lat2) * sin(dLon / 2) * sin(dLon / 2);
    final c = 2 * asin(sqrt(a));

    return earthRadius * c;
  }

  /// Check if device supports native maps
  Future<bool> hasNativeMapsSupport() async {
    try {
      if (Platform.isIOS) {
        // Check for Apple Maps
        final appleMapsUri = Uri.parse('http://maps.apple.com/');
        return await canLaunchUrl(appleMapsUri);
      } else if (Platform.isAndroid) {
        // Check for Google Maps
        final googleMapsUri = Uri.parse('geo:0,0');
        return await canLaunchUrl(googleMapsUri);
      }
      return false;
    } catch (e) {
      AppLogger.warning('Failed to check native maps support: $e');
      return false;
    }
  }

  /// Get available maps applications
  Future<List<String>> getAvailableMapsApps() async {
    final availableApps = <String>[];
    
    try {
      // Test different map applications
      final testCoordinates = '35.6762,139.6503'; // Tokyo
      final urls = _generatePlatformSpecificUrls(testCoordinates, null);
      
      for (int i = 0; i < urls.length; i++) {
        final url = urls[i];
        try {
          final uri = Uri.parse(url);
          if (await canLaunchUrl(uri)) {
            if (url.contains('maps.apple.com')) {
              availableApps.add('Apple Maps');
            } else if (url.contains('comgooglemaps://')) {
              availableApps.add('Google Maps App');
            } else if (url.startsWith('geo:')) {
              availableApps.add('Default Maps App');
            } else if (url.contains('google.com/maps')) {
              availableApps.add('Google Maps Web');
            }
          }
        } catch (e) {
          // Skip this app
        }
      }
    } catch (e) {
      AppLogger.error('Failed to get available maps apps: $e');
    }
    
    return availableApps;
  }

  /// Get circuit breaker statistics
  Map<String, dynamic> getCircuitBreakerStats() {
    return _circuitBreaker.getStats();
  }

  /// Reset circuit breaker
  void resetCircuitBreaker() {
    _circuitBreaker.reset();
    AppLogger.info('Maps circuit breaker reset');
  }
}