import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_state.freezed.dart';

/// Global application state
@freezed
class AppState with _$AppState {
  const factory AppState({
    @Default(false) bool isOffline,
    @Default(false) bool isLoading,
    @Default(false) bool showDebugOverlay,
    String? currentUserId,
    String? userName,
  }) = _AppState;
}

/// Chat screen state
@freezed
class ChatState with _$ChatState {
  const factory ChatState({
    @Default([]) List<ChatMessage> messages,
    @Default(false) bool isStreaming,
    @Default(false) bool isLoading,
    String? currentItinerary,
    String? error,
  }) = _ChatState;
}

/// Chat message model
@freezed
class ChatMessage with _$ChatMessage {
  const factory ChatMessage({
    required String id,
    required String content,
    required MessageType type,
    required DateTime timestamp,
    @Default(false) bool isStreaming,
    int? tokenCount,
  }) = _ChatMessage;
}

/// Message type enumeration
enum MessageType {
  user,
  assistant,
  system,
  error,
}

/// Itinerary state
@freezed
class ItineraryState with _$ItineraryState {
  const factory ItineraryState({
    @Default([]) List<Itinerary> savedItineraries,
    @Default(false) bool isLoading,
    @Default(false) bool isSaving,
    String? error,
  }) = _ItineraryState;
}

/// Itinerary model
@freezed
class Itinerary with _$Itinerary {
  const factory Itinerary({
    required String id,
    required String title,
    required DateTime startDate,
    required DateTime endDate,
    required List<Day> days,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default(0) int tokenUsage,
  }) = _Itinerary;
}

/// Day model
@freezed
class Day with _$Day {
  const factory Day({
    required String date,
    required String summary,
    required List<Activity> items,
  }) = _Day;
}

/// Activity model
@freezed
class Activity with _$Activity {
  const factory Activity({
    required String time,
    required String activity,
    required String location, // "latitude,longitude"
    String? description,
    String? mapUrl,
  }) = _Activity;
}

/// Token usage state
@freezed
class TokenUsageState with _$TokenUsageState {
  const factory TokenUsageState({
    @Default(0) int currentSessionTokens,
    @Default(0) int totalTokens,
    @Default(0.0) double estimatedCost,
    @Default([]) List<TokenUsageEntry> history,
  }) = _TokenUsageState;
}

/// Token usage entry
@freezed
class TokenUsageEntry with _$TokenUsageEntry {
  const factory TokenUsageEntry({
    required DateTime timestamp,
    required int tokens,
    required String operation,
    required double cost,
  }) = _TokenUsageEntry;
}