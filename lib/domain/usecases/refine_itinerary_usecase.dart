import 'dart:convert';
import '../entities/entities.dart';
import '../repositories/repositories.dart';

/// State for itinerary refinement process
enum RefineItineraryStatus {
  idle,
  refining,
  completed,
  error,
}

/// State class for itinerary refinement
class RefineItineraryState {
  const RefineItineraryState({
    required this.status,
    this.originalItinerary,
    this.jsonChunks = const [],
    this.refinedItinerary,
    this.error,
    this.tokenUsage,
  });

  final RefineItineraryStatus status;
  final Itinerary? originalItinerary;
  final List<String> jsonChunks;
  final Itinerary? refinedItinerary;
  final String? error;
  final TokenUsage? tokenUsage;

  RefineItineraryState copyWith({
    RefineItineraryStatus? status,
    Itinerary? originalItinerary,
    List<String>? jsonChunks,
    Itinerary? refinedItinerary,
    String? error,
    TokenUsage? tokenUsage,
  }) {
    return RefineItineraryState(
      status: status ?? this.status,
      originalItinerary: originalItinerary ?? this.originalItinerary,
      jsonChunks: jsonChunks ?? this.jsonChunks,
      refinedItinerary: refinedItinerary ?? this.refinedItinerary,
      error: error ?? this.error,
      tokenUsage: tokenUsage ?? this.tokenUsage,
    );
  }

  /// Combined JSON string from all chunks
  String get completeJson => jsonChunks.join('');

  /// Whether refinement is in progress
  bool get isRefining => status == RefineItineraryStatus.refining;

  /// Whether refinement completed successfully
  bool get isCompleted => status == RefineItineraryStatus.completed;

  /// Whether an error occurred
  bool get hasError => status == RefineItineraryStatus.error;

  /// Whether there are changes between original and refined itinerary
  bool get hasChanges {
    if (originalItinerary == null || refinedItinerary == null) return false;
    return originalItinerary != refinedItinerary;
  }
}

/// Use case for refining existing itineraries with follow-up questions
class RefineItineraryUseCase {
  final AIAgentRepository _aiRepository;

  RefineItineraryUseCase(this._aiRepository);

  /// Execute the use case to refine an itinerary
  Stream<RefineItineraryState> execute({
    required String prompt,
    required Itinerary currentItinerary,
    required List<ChatMessage> chatHistory,
  }) async* {
    yield RefineItineraryState(
      status: RefineItineraryStatus.refining,
      originalItinerary: currentItinerary,
    );

    try {
      final jsonChunks = <String>[];
      final currentItineraryJson = json.encode(currentItinerary.toJson());
      
      final stream = _aiRepository.refineItinerary(
        prompt: prompt,
        currentItinerary: currentItineraryJson,
        chatHistory: chatHistory,
      );

      await for (final chunk in stream) {
        jsonChunks.add(chunk);
        yield RefineItineraryState(
          status: RefineItineraryStatus.refining,
          originalItinerary: currentItinerary,
          jsonChunks: List.from(jsonChunks),
        );
      }

      // Try to parse the complete JSON
      final completeJson = jsonChunks.join('');
      try {
        final jsonMap = json.decode(completeJson) as Map<String, dynamic>;
        final refinedItinerary = Itinerary.fromJson(jsonMap);
        
        // Preserve original metadata if not provided in refined version
        final finalItinerary = refinedItinerary.copyWith(
          id: currentItinerary.id,
          createdAt: currentItinerary.createdAt,
          updatedAt: DateTime.now(),
        );
        
        // Get token usage
        final tokenUsageResult = await _aiRepository.getTokenUsage();
        final tokenUsage = tokenUsageResult.isSuccess ? tokenUsageResult.data : null;

        yield RefineItineraryState(
          status: RefineItineraryStatus.completed,
          originalItinerary: currentItinerary,
          jsonChunks: jsonChunks,
          refinedItinerary: finalItinerary,
          tokenUsage: tokenUsage,
        );
      } catch (parseError) {
        yield RefineItineraryState(
          status: RefineItineraryStatus.error,
          originalItinerary: currentItinerary,
          jsonChunks: jsonChunks,
          error: 'Failed to parse refined itinerary JSON: $parseError',
        );
      }
    } catch (error) {
      yield RefineItineraryState(
        status: RefineItineraryStatus.error,
        originalItinerary: currentItinerary,
        error: 'Failed to refine itinerary: $error',
      );
    }
  }

  /// Compare two itineraries and return a list of changes
  List<String> getChanges(Itinerary original, Itinerary refined) {
    final changes = <String>[];

    // Check title changes
    if (original.title != refined.title) {
      changes.add('Title changed from "${original.title}" to "${refined.title}"');
    }

    // Check date changes
    if (original.startDate != refined.startDate || original.endDate != refined.endDate) {
      changes.add('Dates changed from ${original.startDate.toIso8601String().split('T')[0]} - ${original.endDate.toIso8601String().split('T')[0]} to ${refined.startDate.toIso8601String().split('T')[0]} - ${refined.endDate.toIso8601String().split('T')[0]}');
    }

    // Check day count changes
    if (original.days.length != refined.days.length) {
      changes.add('Number of days changed from ${original.days.length} to ${refined.days.length}');
    }

    // Check individual day changes
    final minDays = original.days.length < refined.days.length 
        ? original.days.length 
        : refined.days.length;

    for (int i = 0; i < minDays; i++) {
      final originalDay = original.days[i];
      final refinedDay = refined.days[i];

      if (originalDay.summary != refinedDay.summary) {
        changes.add('Day ${i + 1} summary changed');
      }

      if (originalDay.items.length != refinedDay.items.length) {
        changes.add('Day ${i + 1} activities count changed from ${originalDay.items.length} to ${refinedDay.items.length}');
      }
    }

    return changes;
  }
}