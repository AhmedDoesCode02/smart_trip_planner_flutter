import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../../core/utils/result.dart';
import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/entities.dart';
import 'web_search_service.dart';

/// LLM provider types
enum LLMProvider {
  openai,
  gemini,
  ollama,
}

/// LLM client configuration
class LLMClientConfig {
  const LLMClientConfig({
    required this.provider,
    required this.apiKey,
    required this.model,
    this.baseUrl,
    this.temperature = 0.7,
    this.maxTokens = 4000,
    this.timeout = const Duration(seconds: 60),
  });

  final LLMProvider provider;
  final String apiKey;
  final String model;
  final String? baseUrl;
  final double temperature;
  final int maxTokens;
  final Duration timeout;

  /// Create OpenAI configuration
  factory LLMClientConfig.openAI({
    required String apiKey,
    String model = 'gpt-4-turbo-preview',
    double temperature = 0.7,
    int maxTokens = 4000,
  }) {
    return LLMClientConfig(
      provider: LLMProvider.openai,
      apiKey: apiKey,
      model: model,
      baseUrl: 'https://api.openai.com/v1',
      temperature: temperature,
      maxTokens: maxTokens,
    );
  }

  /// Create Gemini configuration
  factory LLMClientConfig.gemini({
    required String apiKey,
    String model = 'gemini-pro',
    double temperature = 0.7,
    int maxTokens = 4000,
  }) {
    return LLMClientConfig(
      provider: LLMProvider.gemini,
      apiKey: apiKey,
      model: model,
      baseUrl: 'https://generativelanguage.googleapis.com/v1beta',
      temperature: temperature,
      maxTokens: maxTokens,
    );
  }

  /// Create Ollama configuration
  factory LLMClientConfig.ollama({
    String baseUrl = 'http://localhost:11434',
    String model = 'llama2',
    double temperature = 0.7,
    int maxTokens = 4000,
  }) {
    return LLMClientConfig(
      provider: LLMProvider.ollama,
      apiKey: '', // Ollama doesn't require API key
      model: model,
      baseUrl: baseUrl,
      temperature: temperature,
      maxTokens: maxTokens,
    );
  }
}

/// Response from LLM with token usage
class LLMResponse {
  const LLMResponse({
    required this.content,
    required this.tokenUsage,
    this.finishReason,
    this.functionCalls,
  });

  final String content;
  final TokenUsage tokenUsage;
  final String? finishReason;
  final List<Map<String, dynamic>>? functionCalls;

  bool get hasContent => content.isNotEmpty;
  bool get hasFunctionCalls => functionCalls != null && functionCalls!.isNotEmpty;
}

/// Streaming chunk from LLM
class LLMStreamChunk {
  const LLMStreamChunk({
    required this.content,
    this.isComplete = false,
    this.tokenUsage,
    this.functionCall,
  });

  final String content;
  final bool isComplete;
  final TokenUsage? tokenUsage;
  final Map<String, dynamic>? functionCall;
}

/// Client for interacting with various LLM providers
class LLMClient {
  LLMClient({
    required LLMClientConfig config,
    WebSearchService? webSearchService,
    Dio? httpClient,
    Logger? logger,
  }) : _config = config,
       _webSearchService = webSearchService,
       _logger = logger ?? Logger(),
       _dio = httpClient ?? _createDioClient(config);

  final LLMClientConfig _config;
  final WebSearchService? _webSearchService;
  final Logger _logger;
  final Dio _dio;

  // Token usage tracking
  TokenUsage _sessionTokenUsage = TokenUsage.empty();
  final List<TokenUsage> _requestHistory = [];

  static Dio _createDioClient(LLMClientConfig config) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };

    // Add provider-specific headers
    switch (config.provider) {
      case LLMProvider.openai:
        headers['Authorization'] = 'Bearer ${config.apiKey}';
        break;
      case LLMProvider.gemini:
        // Gemini uses API key in URL parameters
        break;
      case LLMProvider.ollama:
        // Ollama doesn't require authentication
        break;
    }

    return Dio(BaseOptions(
      baseUrl: config.baseUrl ?? '',
      connectTimeout: config.timeout,
      receiveTimeout: config.timeout,
      headers: headers,
    ));
  }

  /// Generate completion with streaming support
  Stream<LLMStreamChunk> generateStream({
    required List<ChatMessage> messages,
    bool enableFunctionCalling = true,
    Map<String, dynamic>? context,
  }) async* {
    try {
      _logger.i('Generating LLM stream with ${messages.length} messages');

      final requestMessages = _convertMessages(messages);
      final tools = enableFunctionCalling ? _buildTools() : null;

      switch (_config.provider) {
        case LLMProvider.openai:
          yield* _streamOpenAI(requestMessages, tools, context);
          break;
        case LLMProvider.gemini:
          yield* _streamGemini(requestMessages, tools, context);
          break;
        case LLMProvider.ollama:
          yield* _streamOllama(requestMessages, tools, context);
          break;
      }
    } catch (e, stackTrace) {
      _logger.e('LLM stream generation failed', error: e, stackTrace: stackTrace);
      throw LLMException('Stream generation failed: $e');
    }
  }

  /// Generate single completion (non-streaming)
  Future<Result<LLMResponse>> generate({
    required List<ChatMessage> messages,
    bool enableFunctionCalling = true,
    Map<String, dynamic>? context,
  }) async {
    try {
      _logger.i('Generating LLM completion with ${messages.length} messages');

      final chunks = <String>[];
      TokenUsage? finalTokenUsage;
      List<Map<String, dynamic>>? functionCalls;

      await for (final chunk in generateStream(
        messages: messages,
        enableFunctionCalling: enableFunctionCalling,
        context: context,
      )) {
        chunks.add(chunk.content);
        
        if (chunk.isComplete) {
          finalTokenUsage = chunk.tokenUsage;
        }
        
        if (chunk.functionCall != null) {
          functionCalls ??= [];
          functionCalls.add(chunk.functionCall!);
        }
      }

      final response = LLMResponse(
        content: chunks.join(),
        tokenUsage: finalTokenUsage ?? TokenUsage.empty(),
        functionCalls: functionCalls,
      );

      // Update session tracking
      _updateTokenUsage(response.tokenUsage);

      return Result.success(response);
    } catch (e, stackTrace) {
      _logger.e('LLM generation failed', error: e, stackTrace: stackTrace);
      return Result.failure(Failure.unknown(message: 'Generation failed: $e'));
    }
  }

  /// Convert ChatMessage entities to API format
  List<Map<String, dynamic>> _convertMessages(List<ChatMessage> messages) {
    return messages.map((message) {
      return {
        'role': _convertMessageType(message.type),
        'content': message.content,
      };
    }).toList();
  }

  /// Convert MessageType to API role
  String _convertMessageType(MessageType type) {
    switch (type) {
      case MessageType.user:
        return 'user';
      case MessageType.assistant:
        return 'assistant';
      case MessageType.system:
        return 'system';
    }
  }

  /// Build function calling tools
  List<Map<String, dynamic>>? _buildTools() {
    if (_webSearchService == null) return null;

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
              'category': {
                'type': 'string',
                'enum': ['restaurants', 'attractions', 'hotels', 'transportation', 'general'],
                'description': 'Category of search (optional)',
              },
            },
            'required': ['query'],
          },
        },
      },
    ];
  }

  /// Stream from OpenAI API
  Stream<LLMStreamChunk> _streamOpenAI(
    List<Map<String, dynamic>> messages,
    List<Map<String, dynamic>>? tools,
    Map<String, dynamic>? context,
  ) async* {
    try {
      final requestData = {
        'model': _config.model,
        'messages': messages,
        'stream': true,
        'temperature': _config.temperature,
        'max_tokens': _config.maxTokens,
        if (tools != null && tools.isNotEmpty) 'tools': tools,
      };

      final response = await _dio.post(
        '/chat/completions',
        data: requestData,
        options: Options(
          responseType: ResponseType.stream,
          headers: {'Accept': 'text/event-stream'},
        ),
      );

      String functionCallBuffer = '';
      Map<String, dynamic>? currentFunctionCall;

      await for (final chunk in response.data.stream) {
        final lines = utf8.decode(chunk).split('\n');
        
        for (final line in lines) {
          if (line.startsWith('data: ')) {
            final data = line.substring(6).trim();
            if (data == '[DONE]') {
              yield const LLMStreamChunk(content: '', isComplete: true);
              return;
            }
            
            try {
              final json = jsonDecode(data);
              final choice = json['choices']?[0];
              final delta = choice?['delta'];
              
              // Handle content
              final content = delta?['content'];
              if (content != null) {
                yield LLMStreamChunk(content: content);
              }
              
              // Handle function calls
              final toolCalls = delta?['tool_calls'];
              if (toolCalls != null) {
                for (final toolCall in toolCalls) {
                  if (toolCall['function'] != null) {
                    final functionData = toolCall['function'];
                    final name = functionData['name'];
                    final arguments = functionData['arguments'];
                    
                    if (name != null) {
                      currentFunctionCall = {'name': name, 'arguments': ''};
                    }
                    
                    if (arguments != null && currentFunctionCall != null) {
                      functionCallBuffer += arguments;
                      currentFunctionCall!['arguments'] = functionCallBuffer;
                      
                      // Try to execute function call if complete
                      if (_isValidJson(functionCallBuffer)) {
                        final result = await _executeFunctionCall(currentFunctionCall!);
                        if (result != null) {
                          yield LLMStreamChunk(
                            content: '',
                            functionCall: result,
                          );
                        }
                        functionCallBuffer = '';
                        currentFunctionCall = null;
                      }
                    }
                  }
                }
              }
              
              // Handle completion
              final finishReason = choice?['finish_reason'];
              if (finishReason != null) {
                // Extract token usage if available
                final usage = json['usage'];
                TokenUsage? tokenUsage;
                if (usage != null) {
                  tokenUsage = TokenUsage(
                    promptTokens: usage['prompt_tokens'] ?? 0,
                    completionTokens: usage['completion_tokens'] ?? 0,
                    totalTokens: usage['total_tokens'] ?? 0,
                  );
                }
                
                yield LLMStreamChunk(
                  content: '',
                  isComplete: true,
                  tokenUsage: tokenUsage,
                );
              }
            } catch (e) {
              // Skip invalid JSON chunks
              continue;
            }
          }
        }
      }
    } catch (e) {
      throw LLMException('OpenAI streaming failed: $e');
    }
  }

  /// Stream from Gemini API
  Stream<LLMStreamChunk> _streamGemini(
    List<Map<String, dynamic>> messages,
    List<Map<String, dynamic>>? tools,
    Map<String, dynamic>? context,
  ) async* {
    try {
      final contents = _convertMessagesToGemini(messages);
      
      final requestData = {
        'contents': contents,
        'generationConfig': {
          'temperature': _config.temperature,
          'maxOutputTokens': _config.maxTokens,
        },
        if (tools != null && tools.isNotEmpty) 'tools': _convertToolsToGemini(tools),
      };

      final response = await _dio.post(
        '/models/${_config.model}:streamGenerateContent?key=${_config.apiKey}',
        data: requestData,
        options: Options(responseType: ResponseType.stream),
      );

      await for (final chunk in response.data.stream) {
        final lines = utf8.decode(chunk).split('\n');
        
        for (final line in lines) {
          if (line.trim().isNotEmpty) {
            try {
              final json = jsonDecode(line);
              final candidates = json['candidates'] as List<dynamic>?;
              
              if (candidates != null && candidates.isNotEmpty) {
                final candidate = candidates[0];
                final content = candidate['content'];
                final parts = content?['parts'] as List<dynamic>?;
                
                if (parts != null && parts.isNotEmpty) {
                  final text = parts[0]['text'];
                  if (text != null) {
                    yield LLMStreamChunk(content: text);
                  }
                }
                
                // Check for completion
                final finishReason = candidate['finishReason'];
                if (finishReason != null) {
                  yield const LLMStreamChunk(content: '', isComplete: true);
                }
              }
            } catch (e) {
              continue;
            }
          }
        }
      }
    } catch (e) {
      throw LLMException('Gemini streaming failed: $e');
    }
  }

  /// Stream from Ollama API
  Stream<LLMStreamChunk> _streamOllama(
    List<Map<String, dynamic>> messages,
    List<Map<String, dynamic>>? tools,
    Map<String, dynamic>? context,
  ) async* {
    try {
      final prompt = _convertMessagesToOllamaPrompt(messages);
      
      final requestData = {
        'model': _config.model,
        'prompt': prompt,
        'stream': true,
        'options': {
          'temperature': _config.temperature,
          'num_predict': _config.maxTokens,
        },
      };

      final response = await _dio.post(
        '/api/generate',
        data: requestData,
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
                yield LLMStreamChunk(content: content);
              }
              
              if (json['done'] == true) {
                yield const LLMStreamChunk(content: '', isComplete: true);
                return;
              }
            } catch (e) {
              continue;
            }
          }
        }
      }
    } catch (e) {
      throw LLMException('Ollama streaming failed: $e');
    }
  }

  /// Convert messages to Gemini format
  List<Map<String, dynamic>> _convertMessagesToGemini(List<Map<String, dynamic>> messages) {
    return messages.map((message) {
      return {
        'role': message['role'] == 'assistant' ? 'model' : 'user',
        'parts': [
          {'text': message['content']},
        ],
      };
    }).toList();
  }

  /// Convert tools to Gemini format
  List<Map<String, dynamic>> _convertToolsToGemini(List<Map<String, dynamic>> tools) {
    return tools.map((tool) {
      return {
        'functionDeclarations': [tool['function']],
      };
    }).toList();
  }

  /// Convert messages to Ollama prompt format
  String _convertMessagesToOllamaPrompt(List<Map<String, dynamic>> messages) {
    final buffer = StringBuffer();
    
    for (final message in messages) {
      final role = message['role'];
      final content = message['content'];
      buffer.writeln('$role: $content\n');
    }
    
    buffer.writeln('assistant:');
    return buffer.toString();
  }

  /// Execute function call
  Future<Map<String, dynamic>?> _executeFunctionCall(Map<String, dynamic> functionCall) async {
    try {
      final name = functionCall['name'];
      final arguments = jsonDecode(functionCall['arguments']);
      
      if (name == 'web_search' && _webSearchService != null) {
        final query = arguments['query'] as String;
        final location = arguments['location'] as String?;
        final category = arguments['category'] as String?;
        
        final result = await _webSearchService!.searchTravel(
          query: query,
          location: location,
          categories: category != null ? [category] : null,
        );
        
        if (result.isSuccess) {
          return {
            'function_name': name,
            'result': result.data!.map((r) => r.toJson()).toList(),
          };
        }
      }
      
      return null;
    } catch (e) {
      _logger.w('Function call execution failed: $e');
      return null;
    }
  }

  /// Check if string is valid JSON
  bool _isValidJson(String str) {
    try {
      jsonDecode(str);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Update token usage tracking
  void _updateTokenUsage(TokenUsage usage) {
    _sessionTokenUsage = _sessionTokenUsage + usage;
    _requestHistory.add(usage);
    
    // Keep only last 100 requests
    if (_requestHistory.length > 100) {
      _requestHistory.removeAt(0);
    }
  }

  /// Get current session token usage
  TokenUsage get sessionTokenUsage => _sessionTokenUsage;

  /// Get token usage history
  List<TokenUsage> get tokenHistory => List.unmodifiable(_requestHistory);

  /// Reset token usage tracking
  void resetTokenUsage() {
    _sessionTokenUsage = TokenUsage.empty();
    _requestHistory.clear();
  }

  /// Check LLM service health
  Future<bool> checkHealth() async {
    try {
      final testMessages = [
        ChatMessage(
          id: 'test',
          content: 'Hello',
          type: MessageType.user,
          timestamp: DateTime.now(),
        ),
      ];
      
      final result = await generate(
        messages: testMessages,
        enableFunctionCalling: false,
      );
      
      return result.isSuccess;
    } catch (e) {
      _logger.w('LLM health check failed: $e');
      return false;
    }
  }

  /// Get provider information
  Map<String, dynamic> getProviderInfo() {
    return {
      'provider': _config.provider.name,
      'model': _config.model,
      'baseUrl': _config.baseUrl,
      'temperature': _config.temperature,
      'maxTokens': _config.maxTokens,
      'sessionTokens': _sessionTokenUsage.totalTokens,
      'requestCount': _requestHistory.length,
    };
  }
}