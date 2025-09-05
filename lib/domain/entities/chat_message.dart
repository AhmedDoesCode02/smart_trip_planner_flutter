import 'package:equatable/equatable.dart';

/// Enum for different types of chat messages
enum MessageType {
  user,
  assistant,
  system,
}

/// Represents a single message in the chat conversation
class ChatMessage extends Equatable {
  const ChatMessage({
    required this.id,
    required this.content,
    required this.type,
    required this.timestamp,
    this.isStreaming = false,
    this.tokenCount,
  });

  final String id;
  final String content;
  final MessageType type;
  final DateTime timestamp;
  final bool isStreaming;
  final int? tokenCount;

  /// Creates a ChatMessage from JSON map
  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      content: json['content'] as String,
      type: MessageType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => MessageType.user,
      ),
      timestamp: DateTime.parse(json['timestamp'] as String),
      isStreaming: json['isStreaming'] as bool? ?? false,
      tokenCount: json['tokenCount'] as int?,
    );
  }

  /// Converts ChatMessage to JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'type': type.name,
      'timestamp': timestamp.toIso8601String(),
      'isStreaming': isStreaming,
      if (tokenCount != null) 'tokenCount': tokenCount,
    };
  }

  /// Creates a copy of this ChatMessage with updated fields
  ChatMessage copyWith({
    String? id,
    String? content,
    MessageType? type,
    DateTime? timestamp,
    bool? isStreaming,
    int? tokenCount,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      content: content ?? this.content,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      isStreaming: isStreaming ?? this.isStreaming,
      tokenCount: tokenCount ?? this.tokenCount,
    );
  }

  /// Creates a user message
  factory ChatMessage.user({
    required String id,
    required String content,
    DateTime? timestamp,
  }) {
    return ChatMessage(
      id: id,
      content: content,
      type: MessageType.user,
      timestamp: timestamp ?? DateTime.now(),
    );
  }

  /// Creates an assistant message
  factory ChatMessage.assistant({
    required String id,
    required String content,
    DateTime? timestamp,
    bool isStreaming = false,
    int? tokenCount,
  }) {
    return ChatMessage(
      id: id,
      content: content,
      type: MessageType.assistant,
      timestamp: timestamp ?? DateTime.now(),
      isStreaming: isStreaming,
      tokenCount: tokenCount,
    );
  }

  /// Creates a system message
  factory ChatMessage.system({
    required String id,
    required String content,
    DateTime? timestamp,
  }) {
    return ChatMessage(
      id: id,
      content: content,
      type: MessageType.system,
      timestamp: timestamp ?? DateTime.now(),
    );
  }

  /// Whether this is a user message
  bool get isUser => type == MessageType.user;

  /// Whether this is an assistant message
  bool get isAssistant => type == MessageType.assistant;

  /// Whether this is a system message
  bool get isSystem => type == MessageType.system;

  /// Formatted timestamp for display
  String get formattedTime {
    final hour = timestamp.hour;
    final minute = timestamp.minute;
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    return '$displayHour:${minute.toString().padLeft(2, '0')} $period';
  }

  @override
  List<Object?> get props => [
        id,
        content,
        type,
        timestamp,
        isStreaming,
        tokenCount,
      ];
}