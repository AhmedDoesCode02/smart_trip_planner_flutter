/// Application-wide constants
class AppConstants {
  AppConstants._();

  // App information
  static const String appName = 'Smart Trip Planner';
  static const String appVersion = '1.0.0';

  // API configuration
  static const String baseUrl = 'https://your-cloud-function-url.com';
  static const Duration requestTimeout = Duration(seconds: 30);
  static const Duration streamTimeout = Duration(minutes: 5);

  // Database configuration
  static const String databaseName = 'trips_database';
  static const int databaseVersion = 1;

  // Chat configuration
  static const int maxChatHistoryLength = 50;
  static const int maxMessageLength = 1000;
  static const Duration typewriterSpeed = Duration(milliseconds: 50);

  // Token usage limits
  static const int maxTokensPerRequest = 4000;
  static const int warningTokenThreshold = 3000;

  // Offline configuration
  static const Duration offlineCheckInterval = Duration(seconds: 5);
  static const int maxRetryAttempts = 3;
  static const Duration retryDelay = Duration(seconds: 2);

  // Maps configuration
  static const String googleMapsUrlScheme = 'https://maps.google.com/';
  static const String appleMapsUrlScheme = 'https://maps.apple.com/';

  // File paths
  static const String fontsPath = 'assets/fonts/';
  static const String imagesPath = 'assets/images/';

  // Validation constants
  static const int minTripDays = 1;
  static const int maxTripDays = 30;
  static const int minBudgetAmount = 0;
  static const int maxBudgetAmount = 100000;

  // Error messages
  static const String networkErrorMessage = 'Please check your internet connection and try again.';
  static const String serverErrorMessage = 'Something went wrong on our end. Please try again later.';
  static const String authErrorMessage = 'Authentication failed. Please check your API key.';
  static const String rateLimitErrorMessage = 'Too many requests. Please wait a moment and try again.';
  static const String jsonParseErrorMessage = 'Failed to process the response. Requesting a new one...';
  static const String offlineMessage = 'You are currently offline. Some features may not be available.';

  // Success messages
  static const String itinerarySavedMessage = 'Itinerary saved successfully!';
  static const String itineraryDeletedMessage = 'Itinerary deleted successfully!';

  // Default values
  static const String defaultUserName = 'Traveler';
  static const String defaultAvatarLetter = 'T';

  // Feature flags
  static const bool enableDebugOverlay = true;
  static const bool enableLogging = true;
  static const bool enableCrashReporting = false;
}