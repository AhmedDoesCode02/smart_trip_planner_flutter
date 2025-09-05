import 'package:uuid/uuid.dart';
import '../entities/entities.dart';
import '../repositories/repositories.dart';

/// State for chat streaming process
enum ChatStatus {
  idle,
  userMessageSent,
  assistantTyping,
  assistantStreaming,
  completed,
  error,
}

/// State class for chat interactions
class ChatState {
  const ChatState({
    required this.status,
    this.messages = const [],
    this.currentStreamingMessage,
    this.error,
    this.tokenUsage,
  });

  final ChatStatus status;
  final List<ChatMessage> messages;
  final ChatMessage? currentStreamingMessage;
  final String? error;
  final TokenUsage? tokenUsage;

  ChatState copyWith({
    ChatStatus? status,
    List<ChatMessage>? messages,
    ChatMessage? currentStreamingMessage,
    String? error,
    TokenUsage? tokenUsage,
  }) {
    return ChatState(
      status: status ?? this.status,
      messages: messages ?? this.messages,
      currentStreamingMessage: currentStreamingMessage ?? this.currentStreamingMessage,
      error: error ?? this.error,
      tokenUsage: tokenUsage ?? this.tokenUsage,
    );
  }

  /// All messages including the current streaming message
  List<ChatMessage> get allMessages {
    if (currentStreamingMessage != null) {
      return [...messages, currentStreamingMessage!];
    }
    return messages;
  }

  /// Whether chat is currently streaming
  bool get isStreaming => status == ChatStatus.assistantStreaming;

  /// Whether an error occurred
  bool get hasError => status == ChatStatus.error;
}

/// Use case for streaming chat interactions with AI agent
class StreamChatUseCase {
  final AIAgentRepository _aiRepository;
  final Uuid _uuid = const Uuid();

  StreamChatUseCase(this._aiRepository);

  /// Execute the use case to stream chat responses
  Stream<ChatState> execute({
    required String message,
    String? currentItinerary,
    required List<ChatMessage> history,
  }) async* {
    try {
      // Create user message
      final userMessage = ChatMessage.user(
        id: _uuid.v4(),
        content: message.trim(),
      );

      // Emit user message
      final updatedHistory = [...history, userMessage];
      yield ChatState(
        status: ChatStatus.userMessageSent,
        messages: updatedHistory,
      );

      // Create initial streaming assistant message
      final assistantMessageId = _uuid.v4();
      var assistantMessage = ChatMessage.assistant(
        id: assistantMessageId,
        content: '',
        isStreaming: true,
      );

      yield ChatState(
        status: ChatStatus.assistantTyping,
        messages: updatedHistory,
        currentStreamingMessage: assistantMessage,
      );

      // Stream the response
      final responseStream = currentItinerary != null
          ? _aiRepository.refineItinerary(
              prompt: message,
              currentItinerary: currentItinerary,
              chatHistory: updatedHistory,
            )
          : _aiRepository.generateItinerary(
              prompt: message,
              chatHistory: updatedHistory,
            );

      await for (final chunk in responseStream) {
        assistantMessage = assistantMessage.copyWith(
          content: assistantMessage.content + chunk,
        );
        
        yield ChatState(
          status: ChatStatus.assistantStreaming,
          messages: updatedHistory,
          currentStreamingMessage: assistantMessage,
        );
      }

      // Get token usage
      final tokenUsageResult = await _aiRepository.getTokenUsage();
      final tokenUsage = tokenUsageResult.isSuccess ? tokenUsageResult.data : null;

      // Mark streaming as complete
      final finalAssistantMessage = assistantMessage.copyWith(
        isStreaming: false,
        tokenCount: tokenUsage?.totalTokens,
      );

      yield ChatState(
        status: ChatStatus.completed,
        messages: [...updatedHistory, finalAssistantMessage],
        tokenUsage: tokenUsage,
      );
    } catch (error) {
      yield ChatState(
        status: ChatStatus.error,
        messages: history,
        error: 'Failed to stream chat: $error',
      );
    }
  }
}