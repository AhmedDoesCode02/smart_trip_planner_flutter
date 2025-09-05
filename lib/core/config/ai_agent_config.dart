import 'dart:io';
import '../utils/logger.dart';
import '../../data/services/llm_client.dart';
import '../../data/services/web_search_service.dart';
import '../../data/services/ai_agent_orchestrator.dart';

/// Configuration manager for AI agent services
class AIAgentConfigManager {
  static const String _openaiApiKeyEnv = 'OPENAI_API_KEY';
  static const String _geminiApiKeyEnv = 'GEMINI_API_KEY';
  static const String _googleSearchApiKeyEnv = 'GOOGLE_SEARCH_API_KEY';
  static const String _googleSearchEngineIdEnv = 'GOOGLE_SEARCH_ENGINE_ID';
  static const String _bingSearchApiKeyEnv = 'BING_SEARCH_API_KEY';
  static const String _llmProviderEnv = 'LLM_PROVIDER';
  static const String _llmModelEnv = 'LLM_MODEL';
  static const String _ollamaBaseUrlEnv = 'OLLAMA_BASE_URL';

  /// Get AI agent orchestrator configuration
  static AIAgentOrchestratorConfig getOrchestratorConfig() {
    final llmConfig = getLLMConfig();
    final webSearchConfig = getWebSearchConfig();

    return AIAgentOrchestratorConfig(
      llmConfig: llmConfig,
      webSearchConfig: webSearchConfig,
      enableWebSearch: webSearchConfig != null,
      enableJsonValidation: true,
      maxRetries: 3,
      retryDelay: const Duration(seconds: 2),
    );
  }

  /// Get LLM client configuration
  static LLMClientConfig getLLMConfig() {
    final provider = _getEnvVar(_llmProviderEnv, 'openai').toLowerCase();
    final model = _getEnvVar(_llmModelEnv, _getDefaultModel(provider));

    switch (provider) {
      case 'openai':
        final apiKey = _getEnvVar(_openaiApiKeyEnv);
        if (apiKey.isEmpty) {
          AppLogger.warning('OpenAI API key not found, falling back to Ollama');
          return _getOllamaConfig(model);
        }
        return LLMClientConfig.openAI(apiKey: apiKey, model: model);

      case 'gemini':
        final apiKey = _getEnvVar(_geminiApiKeyEnv);
        if (apiKey.isEmpty) {
          AppLogger.warning('Gemini API key not found, falling back to Ollama');
          return _getOllamaConfig(model);
        }
        return LLMClientConfig.gemini(apiKey: apiKey, model: model);

      case 'ollama':
        return _getOllamaConfig(model);

      default:
        AppLogger.warning('Unknown LLM provider: $provider, using Ollama');
        return _getOllamaConfig(model);
    }
  }

  /// Get web search configuration
  static WebSearchConfig? getWebSearchConfig() {
    // Try Google Custom Search first
    final googleApiKey = _getEnvVar(_googleSearchApiKeyEnv);
    final googleEngineId = _getEnvVar(_googleSearchEngineIdEnv);

    if (googleApiKey.isNotEmpty && googleEngineId.isNotEmpty) {
      AppLogger.info('Using Google Custom Search for web search');
      return WebSearchConfig.googleCustomSearch(
        apiKey: googleApiKey,
        searchEngineId: googleEngineId,
      );
    }

    // Try Bing Search
    final bingApiKey = _getEnvVar(_bingSearchApiKeyEnv);
    if (bingApiKey.isNotEmpty) {
      AppLogger.info('Using Bing Search for web search');
      return WebSearchConfig.bingSearch(apiKey: bingApiKey);
    }

    AppLogger.warning('No web search API keys found, web search disabled');
    return null;
  }

  /// Get Ollama configuration
  static LLMClientConfig _getOllamaConfig(String model) {
    final baseUrl = _getEnvVar(_ollamaBaseUrlEnv, 'http://localhost:11434');
    AppLogger.info('Using Ollama at $baseUrl with model $model');
    return LLMClientConfig.ollama(baseUrl: baseUrl, model: model);
  }

  /// Get default model for provider
  static String _getDefaultModel(String provider) {
    switch (provider.toLowerCase()) {
      case 'openai':
        return 'gpt-4-turbo-preview';
      case 'gemini':
        return 'gemini-pro';
      case 'ollama':
        return 'llama2';
      default:
        return 'gpt-4-turbo-preview';
    }
  }

  /// Get environment variable with optional default
  static String _getEnvVar(String key, [String defaultValue = '']) {
    return Platform.environment[key] ?? defaultValue;
  }

  /// Check if AI services are properly configured
  static bool isConfigured() {
    final llmConfig = getLLMConfig();
    
    // Check if we have a valid configuration
    if (llmConfig.provider == LLMProvider.ollama) {
      // For Ollama, we assume it's available if configured
      return true;
    }

    // For cloud providers, check if API key is present
    return llmConfig.apiKey.isNotEmpty;
  }

  /// Get configuration summary for debugging
  static Map<String, dynamic> getConfigSummary() {
    final llmConfig = getLLMConfig();
    final webSearchConfig = getWebSearchConfig();

    return {
      'llm': {
        'provider': llmConfig.provider.name,
        'model': llmConfig.model,
        'hasApiKey': llmConfig.apiKey.isNotEmpty,
        'baseUrl': llmConfig.baseUrl,
      },
      'webSearch': webSearchConfig != null ? {
        'provider': webSearchConfig.baseUrl.contains('googleapis.com') 
            ? 'Google' 
            : 'Bing',
        'hasApiKey': webSearchConfig.apiKey.isNotEmpty,
        'maxResults': webSearchConfig.maxResults,
      } : null,
      'isConfigured': isConfigured(),
    };
  }

  /// Validate configuration and return issues
  static List<String> validateConfiguration() {
    final issues = <String>[];
    final llmConfig = getLLMConfig();

    // Check LLM configuration
    if (llmConfig.provider != LLMProvider.ollama && llmConfig.apiKey.isEmpty) {
      issues.add('${llmConfig.provider.name} API key is missing');
    }

    // Check web search configuration
    final webSearchConfig = getWebSearchConfig();
    if (webSearchConfig == null) {
      issues.add('Web search is not configured (optional)');
    }

    // Check Ollama availability if using Ollama
    if (llmConfig.provider == LLMProvider.ollama) {
      // This would require an actual network check
      issues.add('Ollama availability not verified (check if running)');
    }

    return issues;
  }

  /// Create development configuration for testing
  static AIAgentOrchestratorConfig createDevelopmentConfig() {
    AppLogger.info('Creating development configuration');
    
    return AIAgentOrchestratorConfig(
      llmConfig: LLMClientConfig.ollama(
        baseUrl: 'http://localhost:11434',
        model: 'llama2',
      ),
      webSearchConfig: null, // Disable web search in development
      enableWebSearch: false,
      enableJsonValidation: true,
      maxRetries: 2,
      retryDelay: const Duration(seconds: 1),
    );
  }

  /// Create production configuration
  static AIAgentOrchestratorConfig createProductionConfig() {
    AppLogger.info('Creating production configuration');
    
    final config = getOrchestratorConfig();
    
    // Validate production configuration
    final issues = validateConfiguration();
    if (issues.isNotEmpty) {
      AppLogger.warning('Production configuration issues: ${issues.join(', ')}');
    }

    return config;
  }
}