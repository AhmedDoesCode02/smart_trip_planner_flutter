import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../../core/utils/result.dart';
import '../../core/errors/exceptions.dart';
import '../../domain/entities/entities.dart';

/// Configuration for AI agent service
class AIAgentConfig {
  const AIAgentConfig({
    required this.baseUrl,
    required this.apiKey,
    required this.model,
    this.timeout = const Duration(seconds: 30),
    this.maxRetries = 3,
  });

  final String baseUrl;
  final String apiKey;
  final String model;
  final Duration timeout;
  final int maxRetries;

  /// Create config for OpenAI
  factory AIAgentConfig.openAI({
    required String apiKey,
    String model = 'gpt-4-turbo-preview',
  }) {
    return AIAgentConfig(
      baseUrl: 'https://api.openai.com/v1',
      apiKey: apiKey,
      model: model,
    );
  }

  /// Create config for local Ollama
  factory AIAgentConfig.ollama({
    String baseUrl = 'http://localhost:11434',
    String model = 'llama2',
  }) {
    return AIAgentConfig(
      baseUrl: baseUrl,
      apiKey: '', // Ollama doesn't require API key
      model: model,
    );
  }

  /// Create config for Google Gemini
  factory AIAgentConfig.gemini({
    required String apiKey,
    String model = 'gemini-pro',
  }) {
    return AIAgentConfig(
      baseUrl: 'https://generativelanguage.googleapis.com/v1beta',
      apiKey: apiKey,
      model: model,
    );
  }
}

/// Service for interacting with AI agents (OpenAI, Gemini, Ollama)
class AIAgentService {
  AIAgentService({
    required AIAgentConfig config,
    Dio? httpClient,
    Logger? logger,
  }) : _config = config,
       _logger = logger ?? Logger(),
       _dio = httpClient ?? _createDioClient(config);

  final AIAgentConfig _config;
  final Logger _logger;
  final Dio _dio;

  static Dio _createDioClient(AIAgentConfig config) {
    final dio = Dio(BaseOptions(
      baseUrl: config.baseUrl,
      connectTimeout: config.timeout,
      receiveTimeout: config.timeout,
      headers: {
        'Content-Type': 'application/json',
        if (config.apiKey.isNotEmpty) 'Authorization': 'Bearer ${config.apiKey}',
      },
    ));

    // Add logging interceptor
    dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      logPrint: (obj) => Logger().d(obj),
    ));

    return dio;
  }

  /// Generate itinerary with streaming response
  Stream<String> generateItinerary({
    required String prompt,
    String? previousItinerary,
    List<ChatMessage>? chatHistory,
    List<Map<String, dynamic>>? webSearchResults,
  }) async* {
    try {
      _logger.i('Generating itinerary for prompt: $prompt');

      final messages = _buildMessages(
        prompt: prompt,
        previousItinerary: previousItinerary,
        chatHistory: chatHistory,
        webSearchResults: webSearchResults,
      );

      final tools = _buildTools();

      yield* _streamChatCompletion(
        messages: messages,
        tools: tools,
      );
    } catch (e, stackTrace) {
      _logger.e('Error generating itinerary', error: e, stackTrace: stackTrace);
      throw AIServiceException('Failed to generate itinerary: $e');
    }
  }

  /// Refine existing itinerary
  Stream<String> refineItinerary({
    required String prompt,
    required String currentItinerary,
    required List<ChatMessage> chatHistory,
    List<Map<String, dynamic>>? webSearchResults,
  }) async* {
    try {
      _logger.i('Refining itinerary with prompt: $prompt');

      final messages = _buildRefineMessages(
        prompt: prompt,
        currentItinerary: currentItinerary,
        chatHistory: chatHistory,
        webSearchResults: webSearchResults,
      );

      final tools = _buildTools();

      yield* _streamChatCompletion(
        messages: messages,
        tools: tools,
      );
    } catch (e, stackTrace) {
      _logger.e('Error refining itinerary', error: e, stackTrace: stackTrace);
      throw AIServiceException('Failed to refine itinerary: $e');
    }
  }

  /// Build messages for initial itinerary generation
  List<Map<String, dynamic>> _buildMessages({
    required String prompt,
    String? previousItinerary,
    List<ChatMessage>? chatHistory,
    List<Map<String, dynamic>>? webSearchResults,
  }) {
    final messages = <Map<String, dynamic>>[
      {
        'role': 'system',
        'content': _getSystemPrompt(),
      },
    ];

    // Add chat history if available
    if (chatHistory != null) {
      for (final message in chatHistory) {
        messages.add({
          'role': message.type == MessageType.user ? 'user' : 'assistant',
          'content': message.content,
        });
      }
    }

    // Add web search context if available
    if (webSearchResults != null && webSearchResults.isNotEmpty) {
      final searchContext = _formatWebSearchResults(webSearchResults);
      messages.add({
        'role': 'system',
        'content': 'Recent web search results for context:\n$searchContext',
      });
    }

    // Add current user prompt
    messages.add({
      'role': 'user',
      'content': prompt,
    });

    return messages;
  }

  /// Build messages for itinerary refinement
  List<Map<String, dynamic>> _buildRefineMessages({
    required String prompt,
    required String currentItinerary,
    required List<ChatMessage> chatHistory,
    List<Map<String, dynamic>>? webSearchResults,
  }) {
    final messages = <Map<String, dynamic>>[
      {
        'role': 'system',
        'content': _getRefineSystemPrompt(),
      },
      {
        'role': 'assistant',
        'content': 'Current itinerary:\n```json\n$currentItinerary\n```',
      },
    ];

    // Add chat history
    for (final message in chatHistory) {
      messages.add({
        'role': message.type == MessageType.user ? 'user' : 'assistant',
        'content': message.content,
      });
    }

    // Add web search context if available
    if (webSearchResults != null && webSearchResults.isNotEmpty) {
      final searchContext = _formatWebSearchResults(webSearchResults);
      messages.add({
        'role': 'system',
        'content': 'Recent web search results for context:\n$searchContext',
      });
    }

    // Add refinement request
    messages.add({
      'role': 'user',
      'content': prompt,
    });

    return messages;
  }

  /// Get system prompt for itinerary generation
  String _getSystemPrompt() {
    return '''
You are a travel planning AI assistant. Generate detailed, personalized travel itineraries based on user requests.

IMPORTANT: You must respond with a valid JSON object following this exact schema:

{
  "title": "Trip title",
  "startDate": "YYYY-MM-DD",
  "endDate": "YYYY-MM-DD", 
  "days": [
    {
      "date": "YYYY-MM-DD",
      "summary": "Day summary",
      "items": [
        {
          "time": "HH:MM",
          "activity": "Activity description",
          "location": "latitude,longitude",
          "description": "Optional detailed description"
        }
      ]
    }
  ]
}

Guidelines:
- Use real coordinates for locations (latitude,longitude format)
- Include realistic timing for activities
- Consider travel time between locations
- Provide diverse, engaging activities
- Include practical information (opening hours, booking requirements)
- Use web search results when available for current information
- Ensure all JSON is valid and properly formatted
''';
  }

  /// Get system prompt for itinerary refinement
  String _getRefineSystemPrompt() {
    return '''
You are refining an existing travel itinerary based on user feedback. 

IMPORTANT: Respond with the complete updated JSON itinerary following the same schema as before.

Guidelines:
- Make the requested changes while maintaining itinerary coherence
- Adjust timing and logistics as needed
- Keep unchanged parts of the itinerary intact
- Use web search results for current information about new suggestions
- Ensure all JSON is valid and properly formatted
''';
  }

  /// Build function calling tools
  List<Map<String, dynamic>> _buildTools() {
    return [
      {
        'type': 'function',
        'function': {
          'name': 'web_search',
          'description': 'Search the web for current information about places, activities, restaurants, etc.',
          'parameters': {
            'type': 'object',
            'properties': {
              'query': {
                'type': 'string',
                'description': 'Search query for current information',
              },
              'location': {
                'type': 'string',
                'description': 'Location context for the search (optional)',
              },
            },
            'required': ['query'],
          },
        },
      },
    ];
  }

  /// Format web search results for context
  String _formatWebSearchResults(List<Map<String, dynamic>> results) {
    final buffer = StringBuffer();
    for (int i = 0; i < results.length && i < 5; i++) {
      final result = results[i];
      buffer.writeln('${i + 1}. ${result['title']}');
      buffer.writeln('   ${result['snippet']}');
      if (result['url'] != null) {
        buffer.writeln('   URL: ${result['url']}');
      }
      buffer.writeln();
    }
    return buffer.toString();
  }

  /// Stream chat completion from AI service
  Stream<String> _streamChatCompletion({
    required List<Map<String, dynamic>> messages,
    List<Map<String, dynamic>>? tools,
  }) async* {
    try {
      final requestData = _buildRequestData(messages, tools);
      
      // For OpenAI-compatible APIs
      if (_config.baseUrl.contains('openai.com')) {
        yield* _streamOpenAI(requestData);
      } 
      // For Ollama
      else if (_config.baseUrl.contains('localhost') || _config.baseUrl.contains('ollama')) {
        yield* _streamOllama(requestData);
      }
      // For Gemini
      else if (_config.baseUrl.contains('googleapis.com')) {
        yield* _streamGemini(requestData);
      }
      else {
        throw AIServiceException('Unsupported AI service: ${_config.baseUrl}');
      }
    } catch (e) {
      _logger.e('Error in stream chat completion: $e');
      rethrow;
    }
  }

  /// Build request data for API call
  Map<String, dynamic> _buildRequestData(
    List<Map<String, dynamic>> messages,
    List<Map<String, dynamic>>? tools,
  ) {
    return {
      'model': _config.model,
      'messages': messages,
      'stream': true,
      'temperature': 0.7,
      'max_tokens': 4000,
      if (tools != null && tools.isNotEmpty) 'tools': tools,
    };
  }

  /// Stream from OpenAI API
  Stream<String> _streamOpenAI(Map<String, dynamic> requestData) async* {
    try {
      final response = await _dio.post(
        '/chat/completions',
        data: requestData,
        options: Options(
          responseType: ResponseType.stream,
          headers: {'Accept': 'text/event-stream'},
        ),
      );

      await for (final chunk in response.data.stream) {
        final lines = utf8.decode(chunk).split('\n');
        for (final line in lines) {
          if (line.startsWith('data: ')) {
            final data = line.substring(6).trim();
            if (data == '[DONE]') return;
            
            try {
              final json = jsonDecode(data);
              final content = json['choices']?[0]?['delta']?['content'];
              if (content != null) {
                yield content as String;
              }
            } catch (e) {
              // Skip invalid JSON chunks
              continue;
            }
          }
        }
      }
    } catch (e) {
      throw AIServiceException('OpenAI API error: $e');
    }
  }

  /// Stream from Ollama API
  Stream<String> _streamOllama(Map<String, dynamic> requestData) async* {
    try {
      // Adapt request format for Ollama
      final ollamaRequest = {
        'model': _config.model,
        'prompt': _buildOllamaPrompt(requestData['messages']),
        'stream': true,
      };

      final response = await _dio.post(
        '/api/generate',
        data: ollamaRequest,
        options: Options(responseType: ResponseType.stream),
      );

      await for (final chunk in response.data.stream) {
        final lines = utf8.decode(chunk).split('\n');
        for (final line in lines) {
          if (line.trim().isNotEmpty) {
            try {
              final json = jsonDecode(line);
              final content = json['response'];
              if (content != null) {
                yield content as String;
              }
              if (json['done'] == true) return;
            } catch (e) {
              continue;
            }
          }
        }
      }
    } catch (e) {
      throw AIServiceException('Ollama API error: $e');
    }
  }

  /// Stream from Gemini API
  Stream<String> _streamGemini(Map<String, dynamic> requestData) async* {
    try {
      // Adapt request format for Gemini
      final geminiRequest = {
        'contents': _buildGeminiContents(requestData['messages']),
        'generationConfig': {
          'temperature': 0.7,
          'maxOutputTokens': 4000,
        },
      };

      final response = await _dio.post(
        '/models/${_config.model}:streamGenerateContent?key=${_config.apiKey}',
        data: geminiRequest,
        options: Options(responseType: ResponseType.stream),
      );

      await for (final chunk in response.data.stream) {
        final lines = utf8.decode(chunk).split('\n');
        for (final line in lines) {
          if (line.trim().isNotEmpty) {
            try {
              final json = jsonDecode(line);
              final content = json['candidates']?[0]?['content']?['parts']?[0]?['text'];
              if (content != null) {
                yield content as String;
              }
            } catch (e) {
              continue;
            }
          }
        }
      }
    } catch (e) {
      throw AIServiceException('Gemini API error: $e');
    }
  }

  /// Build prompt for Ollama from messages
  String _buildOllamaPrompt(List<Map<String, dynamic>> messages) {
    final buffer = StringBuffer();
    for (final message in messages) {
      final role = message['role'];
      final content = message['content'];
      buffer.writeln('$role: $content\n');
    }
    buffer.writeln('assistant:');
    return buffer.toString();
  }

  /// Build contents for Gemini from messages
  List<Map<String, dynamic>> _buildGeminiContents(List<Map<String, dynamic>> messages) {
    return messages.map((message) {
      return {
        'role': message['role'] == 'assistant' ? 'model' : 'user',
        'parts': [
          {'text': message['content']},
        ],
      };
    }).toList();
  }

  /// Get token usage from last request
  Future<TokenUsage> getLastTokenUsage() async {
    // This would be implemented based on the specific AI service
    // For now, return a placeholder
    return TokenUsage.empty();
  }

  /// Check service health
  Future<bool> checkHealth() async {
    try {
      // Simple health check - try a minimal request
      final response = await _dio.get('/models');
      return response.statusCode == 200;
    } catch (e) {
      _logger.w('Health check failed: $e');
      return false;
    }
  }
}