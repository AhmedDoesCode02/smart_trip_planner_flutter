import '../../core/utils/result.dart';
import '../entities/entities.dart';

/// Repository interface for AI agent interactions
abstract class AIAgentRepository {
  /// Generate a new itinerary from a user prompt
  /// Returns a stream of JSON chunks that can be parsed into an Itinerary
  Stream<String> generateItinerary({
    required String prompt,
    String? previousItinerary,
    List<ChatMessage>? chatHistory,
  });

  /// Refine an existing itinerary with follow-up questions
  /// Returns a stream of JSON chunks for the updated itinerary
  Stream<String> refineItinerary({
    required String prompt,
    required String currentItinerary,
    required List<ChatMessage> chatHistory,
  });

  /// Get current token usage statistics
  Future<Result<TokenUsage>> getTokenUsage();

  /// Check if the AI agent service is available
  Future<Result<bool>> checkServiceHealth();

  /// Reset token usage statistics
  Future<Result<void>> resetTokenUsage();
}