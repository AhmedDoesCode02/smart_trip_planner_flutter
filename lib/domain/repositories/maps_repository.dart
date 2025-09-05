import '../../core/utils/result.dart';

/// Repository interface for maps integration
abstract class MapsRepository {
  /// Open a location in the device's default maps app
  Future<Result<void>> openLocation(String coordinates, String? locationName);

  /// Check if maps can be launched on this device
  Future<bool> canLaunchMaps();

  /// Generate a maps URL for the given coordinates
  String generateMapsUrl(String coordinates, String? locationName);

  /// Validate coordinate format (latitude,longitude)
  bool validateCoordinates(String coordinates);
}