import 'dart:convert';
import '../entities/entities.dart';
import '../repositories/repositories.dart';

/// State for itinerary generation process
enum GenerateItineraryStatus {
  idle,
  generating,
  completed,
  error,
}

/// State class for itinerary generation
class GenerateItineraryState {
  const GenerateItineraryState({
    required this.status,
    this.jsonChunks = const [],
    this.itinerary,
    this.error,
    this.tokenUsage,
  });

  final GenerateItineraryStatus status;
  final List<String> jsonChunks;
  final Itinerary? itinerary;
  final String? error;
  final TokenUsage? tokenUsage;

  GenerateItineraryState copyWith({
    GenerateItineraryStatus? status,
    List<String>? jsonChunks,
    Itinerary? itinerary,
    String? error,
    TokenUsage? tokenUsage,
  }) {
    return GenerateItineraryState(
      status: status ?? this.status,
      jsonChunks: jsonChunks ?? this.jsonChunks,
      itinerary: itinerary ?? this.itinerary,
      error: error ?? this.error,
      tokenUsage: tokenUsage ?? this.tokenUsage,
    );
  }

  /// Combined JSON string from all chunks
  String get completeJson => jsonChunks.join('');

  /// Whether generation is in progress
  bool get isGenerating => status == GenerateItineraryStatus.generating;

  /// Whether generation completed successfully
  bool get isCompleted => status == GenerateItineraryStatus.completed;

  /// Whether an error occurred
  bool get hasError => status == GenerateItineraryStatus.error;
}

/// Use case for generating travel itineraries with streaming support
class GenerateItineraryUseCase {
  final AIAgentRepository _aiRepository;

  GenerateItineraryUseCase(this._aiRepository);

  /// Execute the use case to generate an itinerary
  Stream<GenerateItineraryState> execute({
    required String prompt,
    String? previousItinerary,
    List<ChatMessage>? chatHistory,
  }) async* {
    yield const GenerateItineraryState(status: GenerateItineraryStatus.generating);

    try {
      final jsonChunks = <String>[];
      
      final stream = _aiRepository.generateItinerary(
        prompt: prompt,
        previousItinerary: previousItinerary,
        chatHistory: chatHistory,
      );

      await for (final chunk in stream) {
        jsonChunks.add(chunk);
        yield GenerateItineraryState(
          status: GenerateItineraryStatus.generating,
          jsonChunks: List.from(jsonChunks),
        );
      }

      // Try to parse the complete JSON
      final completeJson = jsonChunks.join('');
      try {
        final jsonMap = json.decode(completeJson) as Map<String, dynamic>;
        final itinerary = Itinerary.fromJson(jsonMap);
        
        // Get token usage
        final tokenUsageResult = await _aiRepository.getTokenUsage();
        final tokenUsage = tokenUsageResult.isSuccess ? tokenUsageResult.data : null;

        yield GenerateItineraryState(
          status: GenerateItineraryStatus.completed,
          jsonChunks: jsonChunks,
          itinerary: itinerary,
          tokenUsage: tokenUsage,
        );
      } catch (parseError) {
        yield GenerateItineraryState(
          status: GenerateItineraryStatus.error,
          jsonChunks: jsonChunks,
          error: 'Failed to parse itinerary JSON: $parseError',
        );
      }
    } catch (error) {
      yield GenerateItineraryState(
        status: GenerateItineraryStatus.error,
        error: 'Failed to generate itinerary: $error',
      );
    }
  }
}