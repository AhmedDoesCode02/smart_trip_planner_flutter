import '../../core/utils/result.dart';

/// Search result from web search
class SearchResult {
  const SearchResult({
    required this.title,
    required this.url,
    required this.snippet,
    this.publishedDate,
  });

  final String title;
  final String url;
  final String snippet;
  final DateTime? publishedDate;

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'url': url,
      'snippet': snippet,
      if (publishedDate != null) 'publishedDate': publishedDate!.toIso8601String(),
    };
  }

  factory SearchResult.fromJson(Map<String, dynamic> json) {
    return SearchResult(
      title: json['title'] as String,
      url: json['url'] as String,
      snippet: json['snippet'] as String,
      publishedDate: json['publishedDate'] != null 
          ? DateTime.parse(json['publishedDate'] as String)
          : null,
    );
  }
}

/// Repository interface for web search functionality
abstract class WebSearchRepository {
  /// Search for information about a location
  Future<Result<List<SearchResult>>> searchLocation({
    required String location,
    String? query,
    int maxResults = 5,
  });

  /// Search for restaurants in a specific location
  Future<Result<List<SearchResult>>> searchRestaurants({
    required String location,
    String? cuisine,
    int maxResults = 5,
  });

  /// Search for activities and attractions in a location
  Future<Result<List<SearchResult>>> searchActivities({
    required String location,
    String? activityType,
    int maxResults = 5,
  });

  /// Search for hotels and accommodations
  Future<Result<List<SearchResult>>> searchAccommodations({
    required String location,
    String? priceRange,
    int maxResults = 5,
  });

  /// General web search with custom query
  Future<Result<List<SearchResult>>> search({
    required String query,
    int maxResults = 10,
  });

  /// Check if web search service is available
  Future<bool> isServiceAvailable();

  /// Get current rate limit status
  Future<Map<String, dynamic>> getRateLimitStatus();
}