import 'package:isar/isar.dart';

part 'chat_message_model.g.dart';

/// Isar collection model for ChatMessage
@collection
class ChatMessageModel {
  ChatMessageModel();
  
  Id id = Isar.autoIncrement;

  @Index()
  late String messageId; // UUID for the message

  @Index()
  late String itineraryId; // Associated itinerary ID

  late String content;

  @Enumerated(EnumType.name)
  late MessageTypeModel type;

  @Index()
  late DateTime timestamp;

  late bool isStreaming;

  int? tokenCount;

  /// Convert from domain model
  factory ChatMessageModel.fromDomain(
    String messageId,
    String itineraryId,
    String content,
    MessageTypeModel type,
    DateTime timestamp,
    bool isStreaming,
    int? tokenCount,
  ) {
    return ChatMessageModel()
      ..messageId = messageId
      ..itineraryId = itineraryId
      ..content = content
      ..type = type
      ..timestamp = timestamp
      ..isStreaming = isStreaming
      ..tokenCount = tokenCount;
  }

  /// Convert to domain model
  Map<String, dynamic> toDomain() {
    return {
      'id': messageId,
      'itineraryId': itineraryId,
      'content': content,
      'type': type,
      'timestamp': timestamp,
      'isStreaming': isStreaming,
      'tokenCount': tokenCount,
    };
  }
}

/// Message type enumeration for Isar
enum MessageTypeModel {
  user,
  assistant,
  system,
  error,
}