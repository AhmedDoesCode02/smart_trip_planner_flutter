import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:trips/data/services/ai_agent_orchestrator.dart';
import 'package:trips/data/services/llm_client.dart';
import 'package:trips/data/services/web_search_service.dart';
import 'package:trips/data/services/json_schema_validator.dart';
import 'package:trips/domain/entities/entities.dart';
import 'package:trips/core/config/ai_agent_config.dart';

void main() {
  group('AI Agent Integration Tests', () {
    late AIAgentOrchestrator orchestrator;
    late AIAgentOrchestratorConfig config;

    setUp(() {
      // Create test configuration
      config = AIAgentOrchestratorConfig(
        llmConfig: LLMClientConfig.ollama(
          baseUrl: 'http://localhost:11434',
          model: 'llama2',
        ),
        webSearchConfig: null, // Disable web search for tests
        enableWebSearch: false,
        enableJsonValidation: true,
        maxRetries: 1,
        retryDelay: const Duration(milliseconds: 100),
      );

      orchestrator = AIAgentOrchestrator(config: config);
    });

    test('should create orchestrator with valid configuration', () {
      expect(orchestrator, isNotNull);
      expect(config.llmConfig.provider, equals(LLMProvider.ollama));
      expect(config.enableJsonValidation, isTrue);
    });

    test('should validate JSON schema correctly', () async {
      final validator = JsonSchemaValidator();
      
      const validJson = '''
      {
        "title": "Test Trip",
        "startDate": "2025-04-10",
        "endDate": "2025-04-12",
        "days": [
          {
            "date": "2025-04-10",
            "summary": "Arrival day",
            "items": [
              {
                "time": "09:00",
                "activity": "Arrive at airport",
                "location": "35.6762,139.6503"
              }
            ]
          }
        ]
      }
      ''';

      final result = await validator.validateItineraryJson(validJson);
      expect(result.isSuccess, isTrue);
      expect(result.data!.title, equals('Test Trip'));
      expect(result.data!.days.length, equals(1));
    });

    test('should reject invalid JSON schema', () async {
      final validator = JsonSchemaValidator();
      
      const invalidJson = '''
      {
        "title": "Test Trip",
        "startDate": "invalid-date",
        "days": []
      }
      ''';

      final result = await validator.validateItineraryJson(invalidJson);
      expect(result.isFailure, isTrue);
    });

    test('should extract JSON from markdown content', () async {
      final validator = JsonSchemaValidator();
      
      const markdownContent = '''
      Here's your itinerary:
      
      ```json
      {
        "title": "Test Trip",
        "startDate": "2025-04-10",
        "endDate": "2025-04-12",
        "days": [
          {
            "date": "2025-04-10",
            "summary": "Arrival day",
            "items": [
              {
                "time": "09:00",
                "activity": "Arrive at airport",
                "location": "35.6762,139.6503"
              }
            ]
          }
        ]
      }
      ```
      
      Enjoy your trip!
      ''';

      final result = await validator.extractAndValidateJson(markdownContent);
      expect(result.isSuccess, isTrue);
      expect(result.data!.title, equals('Test Trip'));
    });

    test('should create AI agent request correctly', () {
      final request = AIAgentRequest(
        prompt: 'Plan a 3-day trip to Tokyo',
        type: AIRequestType.generateItinerary,
        chatHistory: [
          ChatMessage(
            id: '1',
            content: 'Hello',
            type: MessageType.user,
            timestamp: DateTime.now(),
          ),
        ],
      );

      expect(request.prompt, equals('Plan a 3-day trip to Tokyo'));
      expect(request.type, equals(AIRequestType.generateItinerary));
      expect(request.chatHistory!.length, equals(1));
    });

    test('should serialize and deserialize AI agent request', () {
      final originalRequest = AIAgentRequest(
        prompt: 'Plan a trip to Paris',
        type: AIRequestType.generateItinerary,
        context: {'budget': 'mid-range'},
      );

      final json = originalRequest.toJson();
      final deserializedRequest = AIAgentRequest.fromJson(json);

      expect(deserializedRequest.prompt, equals(originalRequest.prompt));
      expect(deserializedRequest.type, equals(originalRequest.type));
      expect(deserializedRequest.context, equals(originalRequest.context));
    });

    test('should validate web search result format', () {
      final result = WebSearchResult.fromGoogleJson({
        'title': 'Best restaurants in Tokyo',
        'snippet': 'Discover amazing dining experiences...',
        'link': 'https://example.com',
        'displayLink': 'example.com',
      });

      expect(result.title, equals('Best restaurants in Tokyo'));
      expect(result.snippet, equals('Discover amazing dining experiences...'));
      expect(result.url, equals('https://example.com'));
      expect(result.displayUrl, equals('example.com'));
    });

    test('should create configuration manager settings', () {
      final configSummary = AIAgentConfigManager.getConfigSummary();
      
      expect(configSummary, containsPair('isConfigured', isA<bool>()));
      expect(configSummary['llm'], isA<Map<String, dynamic>>());
    });

    test('should validate configuration issues', () {
      final issues = AIAgentConfigManager.validateConfiguration();
      
      expect(issues, isA<List<String>>());
      // In test environment, we expect some configuration issues
    });

    test('should create development configuration', () {
      final devConfig = AIAgentConfigManager.createDevelopmentConfig();
      
      expect(devConfig.llmConfig.provider, equals(LLMProvider.ollama));
      expect(devConfig.enableWebSearch, isFalse);
      expect(devConfig.enableJsonValidation, isTrue);
    });
  });

  group('Token Usage Tests', () {
    test('should calculate token usage correctly', () {
      const usage1 = TokenUsage(
        promptTokens: 100,
        completionTokens: 50,
        totalTokens: 150,
      );

      const usage2 = TokenUsage(
        promptTokens: 200,
        completionTokens: 100,
        totalTokens: 300,
      );

      final combined = usage1 + usage2;
      expect(combined.promptTokens, equals(300));
      expect(combined.completionTokens, equals(150));
      expect(combined.totalTokens, equals(450));
    });

    test('should calculate OpenAI cost correctly', () {
      const usage = TokenUsage(
        promptTokens: 1000,
        completionTokens: 500,
        totalTokens: 1500,
      );

      final cost = usage.calculateOpenAICost();
      expect(cost, equals(0.06)); // (1000/1000 * 0.03) + (500/1000 * 0.06)
    });

    test('should format cost for display', () {
      const usage = TokenUsage(
        promptTokens: 100,
        completionTokens: 50,
        totalTokens: 150,
      );

      expect(usage.formattedCost, equals('<\$0.01'));
    });
  });
}