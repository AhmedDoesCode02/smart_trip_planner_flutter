import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../../core/utils/result.dart';
import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';

/// Configuration for web search service
class WebSearchConfig {
  const WebSearchConfig({
    required this.apiKey,
    required this.searchEngineId,
    this.baseUrl = 'https://www.googleapis.com/customsearch/v1',
    this.maxResults = 5,
    this.timeout = const Duration(seconds: 10),
  });

  final String apiKey;
  final String searchEngineId;
  final String baseUrl;
  final int maxResults;
  final Duration timeout;

  /// Create config for Google Custom Search API
  factory WebSearchConfig.googleCustomSearch({
    required String apiKey,
    required String searchEngineId,
    int maxResults = 5,
  }) {
    return WebSearchConfig(
      apiKey: apiKey,
      searchEngineId: searchEngineId,
      maxResults: maxResults,
    );
  }

  /// Create config for Bing Search API
  factory WebSearchConfig.bingSearch({
    required String apiKey,
    int maxResults = 5,
  }) {
    return WebSearchConfig(
      apiKey: apiKey,
      searchEngineId: '', // Not needed for Bing
      baseUrl: 'https://api.bing.microsoft.com/v7.0/search',
      maxResults: maxResults,
    );
  }
}

/// Result from web search
class WebSearchResult {
  const WebSearchResult({
    required this.title,
    required this.snippet,
    required this.url,
    this.displayUrl,
    this.imageUrl,
  });

  final String title;
  final String snippet;
  final String url;
  final String? displayUrl;
  final String? imageUrl;

  factory WebSearchResult.fromGoogleJson(Map<String, dynamic> json) {
    return WebSearchResult(
      title: json['title'] ?? '',
      snippet: json['snippet'] ?? '',
      url: json['link'] ?? '',
      displayUrl: json['displayLink'],
      imageUrl: json['pagemap']?['cse_image']?[0]?['src'],
    );
  }

  factory WebSearchResult.fromBingJson(Map<String, dynamic> json) {
    return WebSearchResult(
      title: json['name'] ?? '',
      snippet: json['snippet'] ?? '',
      url: json['url'] ?? '',
      displayUrl: json['displayUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'snippet': snippet,
      'url': url,
      if (displayUrl != null) 'displayUrl': displayUrl,
      if (imageUrl != null) 'imageUrl': imageUrl,
    };
  }
}

/// Service for performing web searches to enhance itinerary generation
class WebSearchService {
  WebSearchService({
    required WebSearchConfig config,
    Dio? httpClient,
    Logger? logger,
  }) : _config = config,
       _logger = logger ?? Logger(),
       _dio = httpClient ?? _createDioClient(config);

  final WebSearchConfig _config;
  final Logger _logger;
  final Dio _dio;

  static Dio _createDioClient(WebSearchConfig config) {
    return Dio(BaseOptions(
      baseUrl: config.baseUrl,
      connectTimeout: config.timeout,
      receiveTimeout: config.timeout,
      headers: {
        'Content-Type': 'application/json',
      },
    ));
  }

  /// Search for travel-related information
  Future<Result<List<WebSearchResult>>> searchTravel({
    required String query,
    String? location,
    List<String>? categories,
  }) async {
    try {
      _logger.i('Searching for: $query${location != null ? ' in $location' : ''}');

      final enhancedQuery = _enhanceQuery(query, location, categories);
      final results = await _performSearch(enhancedQuery);

      _logger.d('Found ${results.length} search results');
      return Result.success(results);
    } catch (e, stackTrace) {
      _logger.e('Web search failed', error: e, stackTrace: stackTrace);
      return Result.failure(Failure.unknown(message: 'Search failed: $e'));
    }
  }

  /// Search for restaurants in a specific location
  Future<Result<List<WebSearchResult>>> searchRestaurants({
    required String location,
    String? cuisine,
    String? priceRange,
  }) async {
    final query = _buildRestaurantQuery(location, cuisine, priceRange);
    return searchTravel(
      query: query,
      location: location,
      categories: ['restaurants', 'dining'],
    );
  }

  /// Search for attractions and activities
  Future<Result<List<WebSearchResult>>> searchAttractions({
    required String location,
    List<String>? interests,
  }) async {
    final query = _buildAttractionQuery(location, interests);
    return searchTravel(
      query: query,
      location: location,
      categories: ['attractions', 'activities', 'tourism'],
    );
  }

  /// Search for hotels and accommodations
  Future<Result<List<WebSearchResult>>> searchAccommodations({
    required String location,
    String? priceRange,
    List<String>? amenities,
  }) async {
    final query = _buildAccommodationQuery(location, priceRange, amenities);
    return searchTravel(
      query: query,
      location: location,
      categories: ['hotels', 'accommodation'],
    );
  }

  /// Search for transportation options
  Future<Result<List<WebSearchResult>>> searchTransportation({
    required String from,
    required String to,
    String? transportType,
  }) async {
    final query = _buildTransportationQuery(from, to, transportType);
    return searchTravel(
      query: query,
      categories: ['transportation', 'travel'],
    );
  }

  /// Generate search queries from itinerary context
  List<String> generateQueriesFromItinerary({
    required String destination,
    required List<String> activities,
    String? budget,
    int? duration,
  }) {
    final queries = <String>[];

    // Base destination query
    queries.add('best things to do in $destination');

    // Activity-specific queries
    for (final activity in activities.take(3)) {
      queries.add('$activity in $destination');
    }

    // Budget-specific queries
    if (budget != null) {
      queries.add('$budget restaurants in $destination');
      queries.add('$budget hotels in $destination');
    }

    // Duration-specific queries
    if (duration != null) {
      queries.add('$duration day itinerary $destination');
    }

    return queries;
  }

  /// Enhance query with travel-specific terms
  String _enhanceQuery(String query, String? location, List<String>? categories) {
    final buffer = StringBuffer(query);

    if (location != null && !query.toLowerCase().contains(location.toLowerCase())) {
      buffer.write(' in $location');
    }

    // Add current year for recent information
    final currentYear = DateTime.now().year;
    buffer.write(' $currentYear');

    // Add category-specific terms
    if (categories != null && categories.isNotEmpty) {
      final categoryTerms = categories.join(' OR ');
      buffer.write(' ($categoryTerms)');
    }

    return buffer.toString();
  }

  /// Build restaurant search query
  String _buildRestaurantQuery(String location, String? cuisine, String? priceRange) {
    final buffer = StringBuffer('best restaurants');
    
    if (cuisine != null) {
      buffer.write(' $cuisine');
    }
    
    buffer.write(' in $location');
    
    if (priceRange != null) {
      buffer.write(' $priceRange');
    }

    return buffer.toString();
  }

  /// Build attraction search query
  String _buildAttractionQuery(String location, List<String>? interests) {
    final buffer = StringBuffer('top attractions');
    
    if (interests != null && interests.isNotEmpty) {
      buffer.write(' ${interests.join(' ')}');
    }
    
    buffer.write(' in $location');
    
    return buffer.toString();
  }

  /// Build accommodation search query
  String _buildAccommodationQuery(String location, String? priceRange, List<String>? amenities) {
    final buffer = StringBuffer('best hotels');
    
    buffer.write(' in $location');
    
    if (priceRange != null) {
      buffer.write(' $priceRange');
    }
    
    if (amenities != null && amenities.isNotEmpty) {
      buffer.write(' with ${amenities.join(' ')}');
    }

    return buffer.toString();
  }

  /// Build transportation search query
  String _buildTransportationQuery(String from, String to, String? transportType) {
    final buffer = StringBuffer();
    
    if (transportType != null) {
      buffer.write('$transportType from');
    } else {
      buffer.write('how to get from');
    }
    
    buffer.write(' $from to $to');
    
    return buffer.toString();
  }

  /// Perform the actual search request
  Future<List<WebSearchResult>> _performSearch(String query) async {
    if (_config.baseUrl.contains('googleapis.com')) {
      return _searchGoogle(query);
    } else if (_config.baseUrl.contains('bing.microsoft.com')) {
      return _searchBing(query);
    } else {
      throw WebSearchException('Unsupported search provider: ${_config.baseUrl}');
    }
  }

  /// Search using Google Custom Search API
  Future<List<WebSearchResult>> _searchGoogle(String query) async {
    try {
      final response = await _dio.get('', queryParameters: {
        'key': _config.apiKey,
        'cx': _config.searchEngineId,
        'q': query,
        'num': _config.maxResults,
        'safe': 'active',
      });

      final items = response.data['items'] as List<dynamic>? ?? [];
      return items
          .cast<Map<String, dynamic>>()
          .map((item) => WebSearchResult.fromGoogleJson(item))
          .toList();
    } catch (e) {
      throw WebSearchException('Google search failed: $e');
    }
  }

  /// Search using Bing Search API
  Future<List<WebSearchResult>> _searchBing(String query) async {
    try {
      final response = await _dio.get('', 
        queryParameters: {
          'q': query,
          'count': _config.maxResults,
          'safeSearch': 'Moderate',
        },
        options: Options(
          headers: {
            'Ocp-Apim-Subscription-Key': _config.apiKey,
          },
        ),
      );

      final webPages = response.data['webPages']?['value'] as List<dynamic>? ?? [];
      return webPages
          .cast<Map<String, dynamic>>()
          .map((item) => WebSearchResult.fromBingJson(item))
          .toList();
    } catch (e) {
      throw WebSearchException('Bing search failed: $e');
    }
  }

  /// Check if web search is available
  Future<bool> checkAvailability() async {
    try {
      // Test with a simple query
      final result = await searchTravel(query: 'test');
      return result.isSuccess;
    } catch (e) {
      _logger.w('Web search availability check failed: $e');
      return false;
    }
  }

  /// Get rate limit information
  Map<String, dynamic> getRateLimitInfo() {
    // This would be implemented based on the specific search API
    return {
      'provider': _config.baseUrl.contains('googleapis.com') ? 'Google' : 'Bing',
      'maxResults': _config.maxResults,
      'timeout': _config.timeout.inSeconds,
    };
  }
}