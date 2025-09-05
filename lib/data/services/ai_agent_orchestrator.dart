import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'package:logger/logger.dart';
import '../../core/utils/result.dart';
import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/entities.dart';
import 'llm_client.dart';
import 'web_search_service.dart';
import 'json_schema_validator.dart';

/// Configuration for AI agent orchestrator
class AIAgentOrchestratorConfig {
  const AIAgentOrchestratorConfig({
    required this.llmConfig,
    this.webSearchConfig,
    this.enableWebSearch = true,
    this.enableJsonValidation = true,
    this.maxRetries = 3,
    this.retryDelay = const Duration(seconds: 2),
  });

  final LLMClientConfig llmConfig;
  final WebSearchConfig? webSearchConfig;
  final bool enableWebSearch;
  final bool enableJsonValidation;
  final int maxRetries;
  final Duration retryDelay;
}

/// Request for AI agent processing
class AIAgentRequest {
  const AIAgentRequest({
    required this.prompt,
    required this.type,
    this.previousItinerary,
    this.chatHistory,
    this.context,
  });

  final String prompt;
  final AIRequestType type;
  final String? previousItinerary;
  final List<ChatMessage>? chatHistory;
  final Map<String, dynamic>? context;

  Map<String, dynamic> toJson() {
    return {
      'prompt': prompt,
      'type': type.name,
      'previousItinerary': previousItinerary,
      'chatHistory': chatHistory?.map((m) => {
        'id': m.id,
        'content': m.content,
        'type': m.type.name,
        'timestamp': m.timestamp.toIso8601String(),
      }).toList(),
      'context': context,
    };
  }

  factory AIAgentRequest.fromJson(Map<String, dynamic> json) {
    return AIAgentRequest(
      prompt: json['prompt'],
      type: AIRequestType.values.byName(json['type']),
      previousItinerary: json['previousItinerary'],
      chatHistory: (json['chatHistory'] as List<dynamic>?)?.map((m) {
        return ChatMessage(
          id: m['id'],
          content: m['content'],
          type: MessageType.values.byName(m['type']),
          timestamp: DateTime.parse(m['timestamp']),
        );
      }).toList(),
      context: json['context'],
    );
  }
}

/// Response from AI agent processing
class AIAgentResponse {
  const AIAgentResponse({
    required this.content,
    required this.tokenUsage,
    this.itinerary,
    this.webSearchResults,
    this.processingTime,
    this.retryCount = 0,
  });

  final String content;
  final TokenUsage tokenUsage;
  final Itinerary? itinerary;
  final List<WebSearchResult>? webSearchResults;
  final Duration? processingTime;
  final int retryCount;

  bool get hasItinerary => itinerary != null;
  bool get hasWebSearchResults => webSearchResults != null && webSearchResults!.isNotEmpty;
}

/// Type of AI request
enum AIRequestType {
  generateItinerary,
  refineItinerary,
  chatResponse,
}

/// Orchestrator for AI agent processing with isolate support
class AIAgentOrchestrator {
  AIAgentOrchestrator({
    required AIAgentOrchestratorConfig config,
    Logger? logger,
  }) : _config = config,
       _logger = logger ?? Logger() {
    _initialize();
  }

  final AIAgentOrchestratorConfig _config;
  final Logger _logger;

  late final LLMClient _llmClient;
  late final WebSearchService? _webSearchService;
  late final JsonSchemaValidator _jsonValidator;

  // Isolate management
  Isolate? _processingIsolate;
  SendPort? _isolateSendPort;
  final Completer<SendPort> _isolateReady = Completer<SendPort>();

  void _initialize() {
    // Initialize LLM client
    _llmClient = LLMClient(
      config: _config.llmConfig,
      logger: _logger,
    );

    // Initialize web search service if configured
    if (_config.webSearchConfig != null && _config.enableWebSearch) {
      _webSearchService = WebSearchService(
        config: _config.webSearchConfig!,
        logger: _logger,
      );
      
      // Pass web search service to LLM client
      _llmClient = LLMClient(
        config: _config.llmConfig,
        webSearchService: _webSearchService,
        logger: _logger,
      );
    }

    // Initialize JSON validator
    if (_config.enableJsonValidation) {
      _jsonValidator = JsonSchemaValidator(logger: _logger);
    }
  }

  /// Process AI request with streaming response
  Stream<String> processRequestStream(AIAgentRequest request) async* {
    final stopwatch = Stopwatch()..start();
    
    try {
      _logger.i('Processing AI request: ${request.type.name}');

      // Build messages for LLM
      final messages = await _buildMessages(request);

      // Stream response from LLM
      final contentBuffer = StringBuffer();
      TokenUsage? finalTokenUsage;

      await for (final chunk in _llmClient.generateStream(
        messages: messages,
        enableFunctionCalling: _config.enableWebSearch,
        context: request.context,
      )) {
        if (chunk.content.isNotEmpty) {
          contentBuffer.write(chunk.content);
          yield chunk.content;
        }

        if (chunk.isComplete) {
          finalTokenUsage = chunk.tokenUsage;
        }

        // Handle function calls (web search)
        if (chunk.functionCall != null) {
          final searchResults = await _handleFunctionCall(chunk.functionCall!);
          if (searchResults != null) {
            // Inject search results into the stream
            yield '\n\n[Using current web information...]\n\n';
          }
        }
      }

      stopwatch.stop();
      _logger.i('AI request completed in ${stopwatch.elapsedMilliseconds}ms');

      // Validate and extract itinerary if applicable
      if (request.type == AIRequestType.generateItinerary || 
          request.type == AIRequestType.refineItinerary) {
        await _validateAndExtractItinerary(contentBuffer.toString());
      }

    } catch (e, stackTrace) {
      _logger.e('AI request processing failed', error: e, stackTrace: stackTrace);
      yield '\n\nError: Failed to process request. Please try again.';
    }
  }

  /// Process AI request (non-streaming)
  Future<Result<AIAgentResponse>> processRequest(AIAgentRequest request) async {
    final stopwatch = Stopwatch()..start();
    int retryCount = 0;

    while (retryCount <= _config.maxRetries) {
      try {
        _logger.i('Processing AI request (attempt ${retryCount + 1}): ${request.type.name}');

        // Build messages for LLM
        final messages = await _buildMessages(request);

        // Get response from LLM
        final llmResult = await _llmClient.generate(
          messages: messages,
          enableFunctionCalling: _config.enableWebSearch,
          context: request.context,
        );

        if (llmResult.isFailure) {
          throw AIServiceException('LLM generation failed: ${llmResult.failure}');
        }

        final llmResponse = llmResult.data!;
        List<WebSearchResult>? webSearchResults;

        // Handle function calls
        if (llmResponse.hasFunctionCalls) {
          webSearchResults = [];
          for (final functionCall in llmResponse.functionCalls!) {
            final results = await _handleFunctionCall(functionCall);
            if (results != null) {
              webSearchResults.addAll(results);
            }
          }
        }

        // Validate and extract itinerary if applicable
        Itinerary? itinerary;
        if (request.type == AIRequestType.generateItinerary || 
            request.type == AIRequestType.refineItinerary) {
          final itineraryResult = await _validateAndExtractItinerary(llmResponse.content);
          if (itineraryResult.isSuccess) {
            itinerary = itineraryResult.data;
          } else if (retryCount < _config.maxRetries) {
            // Retry if validation failed
            retryCount++;
            await Future.delayed(_config.retryDelay);
            continue;
          }
        }

        stopwatch.stop();

        final response = AIAgentResponse(
          content: llmResponse.content,
          tokenUsage: llmResponse.tokenUsage,
          itinerary: itinerary,
          webSearchResults: webSearchResults,
          processingTime: stopwatch.elapsed,
          retryCount: retryCount,
        );

        _logger.i('AI request completed successfully in ${stopwatch.elapsedMilliseconds}ms');
        return Result.success(response);

      } catch (e, stackTrace) {
        _logger.e('AI request failed (attempt ${retryCount + 1})', error: e, stackTrace: stackTrace);
        
        if (retryCount >= _config.maxRetries) {
          return Result.failure(Failure.unknown(message: 'AI request failed after ${retryCount + 1} attempts: $e'));
        }
        
        retryCount++;
        await Future.delayed(_config.retryDelay);
      }
    }

    return Result.failure(Failure.unknown(message: 'AI request failed after all retry attempts'));
  }

  /// Process request in isolate for heavy computation
  Future<Result<AIAgentResponse>> processRequestInIsolate(AIAgentRequest request) async {
    try {
      // Ensure isolate is ready
      if (_processingIsolate == null) {
        await _startProcessingIsolate();
      }

      final sendPort = await _isolateReady.future;
      final receivePort = ReceivePort();

      // Send request to isolate
      sendPort.send({
        'replyPort': receivePort.sendPort,
        'request': request.toJson(),
        'config': _serializeConfig(),
      });

      // Wait for response
      final response = await receivePort.first;
      receivePort.close();

      if (response['error'] != null) {
        return Result.failure(Failure.unknown(message: response['error']));
      }

      // Deserialize response
      final aiResponse = _deserializeResponse(response['data']);
      return Result.success(aiResponse);

    } catch (e, stackTrace) {
      _logger.e('Isolate processing failed', error: e, stackTrace: stackTrace);
      return Result.failure(Failure.unknown(message: 'Isolate processing failed: $e'));
    }
  }

  /// Build messages for LLM based on request type
  Future<List<ChatMessage>> _buildMessages(AIAgentRequest request) async {
    final messages = <ChatMessage>[];

    // Add system message based on request type
    switch (request.type) {
      case AIRequestType.generateItinerary:
        messages.add(ChatMessage(
          id: 'system',
          content: _getItinerarySystemPrompt(),
          type: MessageType.system,
          timestamp: DateTime.now(),
        ));
        break;
      case AIRequestType.refineItinerary:
        messages.add(ChatMessage(
          id: 'system',
          content: _getRefineSystemPrompt(),
          type: MessageType.system,
          timestamp: DateTime.now(),
        ));
        
        // Add current itinerary context
        if (request.previousItinerary != null) {
          messages.add(ChatMessage(
            id: 'context',
            content: 'Current itinerary:\n```json\n${request.previousItinerary}\n```',
            type: MessageType.assistant,
            timestamp: DateTime.now(),
          ));
        }
        break;
      case AIRequestType.chatResponse:
        messages.add(ChatMessage(
          id: 'system',
          content: _getChatSystemPrompt(),
          type: MessageType.system,
          timestamp: DateTime.now(),
        ));
        break;
    }

    // Add chat history if available
    if (request.chatHistory != null) {
      messages.addAll(request.chatHistory!);
    }

    // Add current user prompt
    messages.add(ChatMessage(
      id: 'user_prompt',
      content: request.prompt,
      type: MessageType.user,
      timestamp: DateTime.now(),
    ));

    return messages;
  }

  /// Handle function call (web search)
  Future<List<WebSearchResult>?> _handleFunctionCall(Map<String, dynamic> functionCall) async {
    try {
      if (functionCall['function_name'] == 'web_search' && _webSearchService != null) {
        final results = functionCall['result'] as List<dynamic>?;
        if (results != null) {
          return results.map((r) => WebSearchResult.fromGoogleJson(r)).toList();
        }
      }
      return null;
    } catch (e) {
      _logger.w('Function call handling failed: $e');
      return null;
    }
  }

  /// Validate and extract itinerary from response
  Future<Result<Itinerary>> _validateAndExtractItinerary(String content) async {
    if (!_config.enableJsonValidation) {
      // Skip validation, return empty result
      return Result.failure(Failure.validation(message: 'JSON validation disabled'));
    }

    return _jsonValidator.extractAndValidateJson(content);
  }

  /// Start processing isolate
  Future<void> _startProcessingIsolate() async {
    final receivePort = ReceivePort();
    
    _processingIsolate = await Isolate.spawn(
      _isolateEntryPoint,
      receivePort.sendPort,
    );

    // Wait for isolate to send its SendPort
    final sendPort = await receivePort.first as SendPort;
    _isolateSendPort = sendPort;
    _isolateReady.complete(sendPort);
  }

  /// Isolate entry point
  static void _isolateEntryPoint(SendPort mainSendPort) {
    final receivePort = ReceivePort();
    mainSendPort.send(receivePort.sendPort);

    receivePort.listen((message) async {
      try {
        final replyPort = message['replyPort'] as SendPort;
        final requestData = message['request'] as Map<String, dynamic>;
        final configData = message['config'] as Map<String, dynamic>;

        // Deserialize request and config
        final request = AIAgentRequest.fromJson(requestData);
        final config = _deserializeConfig(configData);

        // Create orchestrator in isolate
        final orchestrator = AIAgentOrchestrator(config: config);

        // Process request
        final result = await orchestrator.processRequest(request);

        if (result.isSuccess) {
          replyPort.send({
            'data': _serializeResponse(result.data!),
          });
        } else {
          replyPort.send({
            'error': result.failure.toString(),
          });
        }
      } catch (e) {
        final replyPort = message['replyPort'] as SendPort;
        replyPort.send({
          'error': 'Isolate processing error: $e',
        });
      }
    });
  }

  /// Serialize configuration for isolate
  Map<String, dynamic> _serializeConfig() {
    return {
      'llmConfig': {
        'provider': _config.llmConfig.provider.name,
        'apiKey': _config.llmConfig.apiKey,
        'model': _config.llmConfig.model,
        'baseUrl': _config.llmConfig.baseUrl,
        'temperature': _config.llmConfig.temperature,
        'maxTokens': _config.llmConfig.maxTokens,
      },
      'webSearchConfig': _config.webSearchConfig != null ? {
        'apiKey': _config.webSearchConfig!.apiKey,
        'searchEngineId': _config.webSearchConfig!.searchEngineId,
        'baseUrl': _config.webSearchConfig!.baseUrl,
        'maxResults': _config.webSearchConfig!.maxResults,
      } : null,
      'enableWebSearch': _config.enableWebSearch,
      'enableJsonValidation': _config.enableJsonValidation,
      'maxRetries': _config.maxRetries,
    };
  }

  /// Deserialize configuration from isolate
  static AIAgentOrchestratorConfig _deserializeConfig(Map<String, dynamic> data) {
    final llmConfigData = data['llmConfig'] as Map<String, dynamic>;
    final llmConfig = LLMClientConfig(
      provider: LLMProvider.values.byName(llmConfigData['provider']),
      apiKey: llmConfigData['apiKey'],
      model: llmConfigData['model'],
      baseUrl: llmConfigData['baseUrl'],
      temperature: llmConfigData['temperature'],
      maxTokens: llmConfigData['maxTokens'],
    );

    WebSearchConfig? webSearchConfig;
    if (data['webSearchConfig'] != null) {
      final webConfigData = data['webSearchConfig'] as Map<String, dynamic>;
      webSearchConfig = WebSearchConfig(
        apiKey: webConfigData['apiKey'],
        searchEngineId: webConfigData['searchEngineId'],
        baseUrl: webConfigData['baseUrl'],
        maxResults: webConfigData['maxResults'],
      );
    }

    return AIAgentOrchestratorConfig(
      llmConfig: llmConfig,
      webSearchConfig: webSearchConfig,
      enableWebSearch: data['enableWebSearch'],
      enableJsonValidation: data['enableJsonValidation'],
      maxRetries: data['maxRetries'],
    );
  }

  /// Serialize response for isolate
  static Map<String, dynamic> _serializeResponse(AIAgentResponse response) {
    return {
      'content': response.content,
      'tokenUsage': response.tokenUsage.toJson(),
      'itinerary': response.itinerary?.toJson(),
      'webSearchResults': response.webSearchResults?.map((r) => r.toJson()).toList(),
      'processingTime': response.processingTime?.inMilliseconds,
      'retryCount': response.retryCount,
    };
  }

  /// Deserialize response from isolate
  AIAgentResponse _deserializeResponse(Map<String, dynamic> data) {
    return AIAgentResponse(
      content: data['content'],
      tokenUsage: TokenUsage.fromJson(data['tokenUsage']),
      itinerary: data['itinerary'] != null ? Itinerary.fromJson(data['itinerary']) : null,
      webSearchResults: (data['webSearchResults'] as List<dynamic>?)
          ?.map((r) => WebSearchResult.fromGoogleJson(r))
          .toList(),
      processingTime: data['processingTime'] != null 
          ? Duration(milliseconds: data['processingTime']) 
          : null,
      retryCount: data['retryCount'] ?? 0,
    );
  }

  /// Get system prompt for itinerary generation
  String _getItinerarySystemPrompt() {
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

  /// Get system prompt for chat responses
  String _getChatSystemPrompt() {
    return '''
You are a helpful travel planning assistant. Provide informative and engaging responses about travel topics.

Guidelines:
- Be conversational and helpful
- Provide practical travel advice
- Use web search results for current information when available
- Ask clarifying questions when needed
- Keep responses concise but informative
''';
  }

  /// Get current token usage
  TokenUsage get sessionTokenUsage => _llmClient.sessionTokenUsage;

  /// Reset token usage
  void resetTokenUsage() {
    _llmClient.resetTokenUsage();
  }

  /// Check service health
  Future<bool> checkHealth() async {
    try {
      final llmHealthy = await _llmClient.checkHealth();
      final webSearchHealthy = _webSearchService?.checkAvailability() ?? Future.value(true);
      
      return llmHealthy && await webSearchHealthy;
    } catch (e) {
      _logger.w('Health check failed: $e');
      return false;
    }
  }

  /// Get service information
  Map<String, dynamic> getServiceInfo() {
    return {
      'llm': _llmClient.getProviderInfo(),
      'webSearch': _webSearchService?.getRateLimitInfo(),
      'jsonValidation': _config.enableJsonValidation,
      'isolateSupport': _processingIsolate != null,
    };
  }

  /// Dispose resources
  Future<void> dispose() async {
    if (_processingIsolate != null) {
      _processingIsolate!.kill();
      _processingIsolate = null;
    }
  }
}