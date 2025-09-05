import '../../core/utils/result.dart';
import '../entities/entities.dart';

/// Repository interface for local data storage
abstract class LocalRepository {
  /// Save an itinerary to local storage
  Future<Result<void>> saveItinerary(Itinerary itinerary);

  /// Get all saved itineraries
  Future<List<Itinerary>> getAllItineraries();

  /// Get a specific itinerary by ID
  Future<Itinerary?> getItinerary(String id);

  /// Delete an itinerary by ID
  Future<Result<void>> deleteItinerary(String id);

  /// Save chat history for an itinerary
  Future<Result<void>> saveChatHistory(String itineraryId, List<ChatMessage> messages);

  /// Get chat history for an itinerary
  Future<List<ChatMessage>> getChatHistory(String itineraryId);

  /// Clear all local data
  Future<Result<void>> clearAllData();

  /// Get database size and statistics
  Future<Map<String, dynamic>> getDatabaseStats();

  /// Update an existing itinerary
  Future<Result<void>> updateItinerary(Itinerary itinerary);

  /// Check if an itinerary exists
  Future<bool> itineraryExists(String id);
}