# Requirements Document

## Introduction

The Smart Trip Planner is a Flutter 3.x mobile application that leverages AI agents (OpenAI, Gemini, or Ollama) to generate personalized travel itineraries from natural language descriptions. Users can describe trips in conversational language, receive structured day-by-day itineraries with real-time information, refine plans through follow-up questions, and save itineraries locally for offline access. The app features streaming responses, token usage tracking, and integration with maps and web search for enhanced travel planning.

## Requirements

### Requirement 1 (S-1): Create Trip via Chat

**User Story:** As a traveler, I want to describe my trip in natural language and receive a structured itinerary, so that I can get personalized travel recommendations.

#### Acceptance Criteria

1. WHEN the user opens the chat screen THEN the system SHALL provide an input interface for natural language trip descriptions
2. WHEN the user sends a prompt (e.g., "5 days in Kyoto next April, solo, mid-range budget") THEN the system SHALL send the request to an AI agent
3. WHEN the AI agent responds THEN the system SHALL stream a structured JSON itinerary following the specified schema
4. WHEN the JSON is received THEN the system SHALL render the itinerary as rich cards with activities, locations, and timing
5. WHEN displaying the itinerary THEN the system SHALL show streaming text token-by-token like ChatGPT

### Requirement 2 (S-2): Refine Itinerary via Follow-up

**User Story:** As a user, I want to refine my itinerary through follow-up chat messages, so that I can customize the plan to my preferences.

#### Acceptance Criteria

1. WHEN an itinerary is generated THEN the system SHALL allow follow-up chat messages for modifications
2. WHEN the user sends a follow-up (e.g., "Could you swap day 3's hike with a tea ceremony?") THEN the system SHALL send the message with previous JSON and chat history to the AI agent
3. WHEN the agent responds with modifications THEN the system SHALL update the UI diff-style, highlighting changes
4. WHEN changes are made THEN the system SHALL maintain conversation context throughout the session
5. WHEN displaying updates THEN the system SHALL clearly indicate what has been modified

### Requirement 3 (S-3): Save & Revisit Itineraries

**User Story:** As a user, I want to save itineraries locally and revisit them later, so that I can access my travel plans offline.

#### Acceptance Criteria

1. WHEN an itinerary is generated THEN the system SHALL display a "Save" button
2. WHEN the user taps "Save" THEN the system SHALL write the itinerary to local database (Isar/Hive)
3. WHEN the user views the home screen THEN the system SHALL show saved trips in a list
4. WHEN the user taps a saved trip THEN the system SHALL open a read-only view of the itinerary
5. WHEN displaying saved trips THEN the system SHALL show trip title, dates, and summary information

### Requirement 4 (S-4): Offline Access

**User Story:** As a user, I want to access my saved itineraries when offline, so that I can view my travel plans without internet connection.

#### Acceptance Criteria

1. WHEN the device is offline AND the user opens a cached trip THEN the system SHALL display the full itinerary from local storage
2. WHEN the device is offline AND the user attempts new chat THEN the system SHALL show a graceful error message
3. WHEN connectivity is restored THEN the system SHALL allow normal chat functionality to resume
4. WHEN offline THEN the system SHALL clearly indicate the offline status to the user
5. WHEN viewing offline content THEN the system SHALL maintain full functionality for saved itineraries

### Requirement 5 (S-5): Token Usage Metrics

**User Story:** As a user, I want to monitor my API token usage, so that I can be aware of costs and consumption.

#### Acceptance Criteria

1. WHEN an API request is made THEN the system SHALL log the number of tokens per request/response
2. WHEN the user accesses the debug overlay THEN the system SHALL display current token usage statistics
3. WHEN displaying metrics THEN the system SHALL show tokens used in current session and cumulative usage
4. WHEN token costs are calculated THEN the system SHALL provide cost awareness information
5. WHEN viewing the overlay THEN the system SHALL allow toggling the debug information on/off

### Requirement 6 (S-6): Real-time Web Search Integration

**User Story:** As a traveler, I want my itinerary to include real-time information about places and activities, so that I get current and accurate recommendations.

#### Acceptance Criteria

1. WHEN generating an itinerary THEN the AI agent SHALL perform web searches using relevant keywords from the itinerary
2. WHEN searching THEN the system SHALL use keywords like "restaurants in [location]" or "best hotels near [landmark]"
3. WHEN search results are obtained THEN the system SHALL incorporate real-time information into the itinerary
4. WHEN displaying activities THEN the system SHALL include current information about availability, hours, and recommendations
5. WHEN web search fails THEN the system SHALL gracefully fallback to general recommendations

### Requirement 7: Maps Integration

**User Story:** As a user, I want to view locations on maps, so that I can navigate to activities and understand geographical context.

#### Acceptance Criteria

1. WHEN an itinerary item has location coordinates THEN the system SHALL display the location as tappable
2. WHEN the user taps a location THEN the system SHALL open Google Maps/Apple Maps with the coordinates
3. WHEN displaying locations THEN the system SHALL show them in the format "latitude,longitude"
4. WHEN maps are opened THEN the system SHALL pass the correct coordinates and location name
5. WHEN maps integration fails THEN the system SHALL show an appropriate error message

### Requirement 8: Error Handling

**User Story:** As a user, I want the app to handle errors gracefully, so that I have a smooth experience even when issues occur.

#### Acceptance Criteria

1. WHEN a 401 authentication error occurs THEN the system SHALL display an appropriate authentication error message
2. WHEN a 429 rate limit error occurs THEN the system SHALL show a rate limiting message and suggest retry timing
3. WHEN network connectivity is lost THEN the system SHALL display a network error and enable offline mode
4. WHEN JSON schema errors occur THEN the system SHALL log the error and request a new response from the AI
5. WHEN any API error occurs THEN the system SHALL provide user-friendly error messages with suggested actions

### Requirement 9: Architecture and Performance

**User Story:** As a developer, I want the app to follow clean architecture principles, so that it is maintainable and testable.

#### Acceptance Criteria

1. WHEN implementing the app THEN the system SHALL follow clean architecture (data → domain → presentation)
2. WHEN managing state THEN the system SHALL use Riverpod 3 or Flutter Bloc for state management
3. WHEN handling data persistence THEN the system SHALL use Isar (preferred) or Hive behind a repository interface
4. WHEN implementing the AI agent THEN the system SHALL use a serverless Cloud Function or local isolate
5. WHEN the agent processes requests THEN it SHALL receive user prompt, previous itinerary JSON, and chat history

### Requirement 10: Testing Coverage

**User Story:** As a developer, I want comprehensive test coverage, so that the app is reliable and maintainable.

#### Acceptance Criteria

1. WHEN implementing the app THEN the system SHALL achieve ≥60% test coverage
2. WHEN testing repositories THEN the system SHALL include unit tests for all repository methods
3. WHEN testing the agent wrapper THEN the system SHALL include unit tests for AI integration
4. WHEN testing UI components THEN the system SHALL include widget tests for chat and itinerary views
5. WHEN testing HTTP calls THEN the system SHALL use http_mock_adapter or similar for mocking