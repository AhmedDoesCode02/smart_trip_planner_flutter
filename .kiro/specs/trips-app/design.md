# Design Document

## Overview

The Smart Trip Planner follows a clean architecture pattern with clear separation between data, domain, and presentation layers. The app integrates with AI agents through a serverless backend, implements real-time streaming UI, and provides offline-first data persistence. The design emphasizes user experience with smooth animations, real-time feedback, and intuitive navigation matching the provided Figma specifications.

## Architecture

### High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Presentation Layer                        │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐  │
│  │ Chat Screen │  │ Home Screen │  │ Itinerary Detail    │  │
│  │             │  │             │  │ Screen              │  │
│  └─────────────┘  └─────────────┘  └─────────────────────┘  │
│                           │                                 │
│  ┌─────────────────────────────────────────────────────────┐  │
│  │              State Management (Riverpod)                │  │
│  └─────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
                              │
┌─────────────────────────────────────────────────────────────┐
│                     Domain Layer                            │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐  │
│  │ Chat        │  │ Itinerary   │  │ Token Usage         │  │
│  │ Use Cases   │  │ Use Cases   │  │ Use Cases           │  │
│  └─────────────┘  └─────────────┘  └─────────────────────┘  │
│                                                             │
│  ┌─────────────────────────────────────────────────────────┐  │
│  │                    Entities                             │  │
│  │  • Itinerary  • Day  • Activity  • ChatMessage         │  │
│  └─────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
                              │
┌─────────────────────────────────────────────────────────────┐
│                      Data Layer                             │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐  │
│  │ AI Agent    │  │ Local       │  │ Maps & Web Search   │  │
│  │ Repository  │  │ Repository  │  │ Repository          │  │
│  └─────────────┘  └─────────────┘  └─────────────────────┘  │
│         │                │                    │             │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐  │
│  │ Cloud       │  │ Isar        │  │ HTTP Client &       │  │
│  │ Function    │  │ Database    │  │ URL Launcher        │  │
│  └─────────────┘  └─────────────┘  └─────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

### AI Agent Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                  Cloud Function / Isolate                   │
│                                                             │
│  ┌─────────────────────────────────────────────────────────┐  │
│  │                Input Processing                         │  │
│  │  • User Prompt                                          │  │
│  │  • Previous Itinerary JSON                              │  │
│  │  • Chat History                                         │  │
│  └─────────────────────────────────────────────────────────┘  │
│                              │                             │
│  ┌─────────────────────────────────────────────────────────┐  │
│  │                 LLM Integration                         │  │
│  │  • OpenAI GPT / Gemini / Ollama                        │  │
│  │  • Function Calling / Tool Calling                     │  │
│  │  • Web Search Tool                                     │  │
│  └─────────────────────────────────────────────────────────┘  │
│                              │                             │
│  ┌─────────────────────────────────────────────────────────┐  │
│  │              JSON Validation & Output                   │  │
│  │  • Schema Validation                                    │  │
│  │  • Structured Itinerary Response                       │  │
│  │  • Token Usage Tracking                                │  │
│  └─────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

## Components and Interfaces

### Core Entities

#### Itinerary Entity
```dart
class Itinerary {
  final String id;
  final String title;
  final DateTime startDate;
  final DateTime endDate;
  final List<Day> days;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int tokenUsage;
}
```

#### Day Entity
```dart
class Day {
  final String date;
  final String summary;
  final List<Activity> items;
}
```

#### Activity Entity
```dart
class Activity {
  final String time;
  final String activity;
  final String location; // "latitude,longitude"
  final String? description;
  final String? mapUrl;
}
```

#### ChatMessage Entity
```dart
class ChatMessage {
  final String id;
  final String content;
  final MessageType type; // user, assistant, system
  final DateTime timestamp;
  final bool isStreaming;
  final int? tokenCount;
}
```

### Repository Interfaces

#### AI Agent Repository
```dart
abstract class AIAgentRepository {
  Stream<String> generateItinerary({
    required String prompt,
    String? previousItinerary,
    List<ChatMessage>? chatHistory,
  });
  
  Stream<String> refineItinerary({
    required String prompt,
    required String currentItinerary,
    required List<ChatMessage> chatHistory,
  });
  
  Future<TokenUsage> getTokenUsage();
}
```

#### Local Storage Repository
```dart
abstract class LocalRepository {
  Future<void> saveItinerary(Itinerary itinerary);
  Future<List<Itinerary>> getAllItineraries();
  Future<Itinerary?> getItinerary(String id);
  Future<void> deleteItinerary(String id);
  Future<void> saveChatHistory(String itineraryId, List<ChatMessage> messages);
  Future<List<ChatMessage>> getChatHistory(String itineraryId);
}
```

#### Maps Repository
```dart
abstract class MapsRepository {
  Future<void> openLocation(String coordinates, String? locationName);
  Future<bool> canLaunchMaps();
}
```

### Use Cases

#### Generate Itinerary Use Case
```dart
class GenerateItineraryUseCase {
  Stream<GenerateItineraryState> execute({
    required String prompt,
    String? previousItinerary,
    List<ChatMessage>? chatHistory,
  });
}
```

#### Save Itinerary Use Case
```dart
class SaveItineraryUseCase {
  Future<Result<void>> execute(Itinerary itinerary);
}
```

#### Stream Chat Use Case
```dart
class StreamChatUseCase {
  Stream<ChatState> execute({
    required String message,
    required String? currentItinerary,
    required List<ChatMessage> history,
  });
}
```

## Data Models

### JSON Schema for Itinerary Response

```json
{
  "type": "object",
  "required": ["title", "startDate", "endDate", "days"],
  "properties": {
    "title": {
      "type": "string",
      "description": "Trip title"
    },
    "startDate": {
      "type": "string",
      "format": "date",
      "description": "Trip start date (YYYY-MM-DD)"
    },
    "endDate": {
      "type": "string",
      "format": "date",
      "description": "Trip end date (YYYY-MM-DD)"
    },
    "days": {
      "type": "array",
      "items": {
        "type": "object",
        "required": ["date", "summary", "items"],
        "properties": {
          "date": {
            "type": "string",
            "format": "date"
          },
          "summary": {
            "type": "string",
            "description": "Day summary"
          },
          "items": {
            "type": "array",
            "items": {
              "type": "object",
              "required": ["time", "activity", "location"],
              "properties": {
                "time": {
                  "type": "string",
                  "pattern": "^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$"
                },
                "activity": {
                  "type": "string"
                },
                "location": {
                  "type": "string",
                  "description": "Coordinates in format 'latitude,longitude'"
                }
              }
            }
          }
        }
      }
    }
  }
}
```

### Database Schema (Isar)

#### Itinerary Collection
```dart
@collection
class ItineraryModel {
  Id id = Isar.autoIncrement;
  late String title;
  late DateTime startDate;
  late DateTime endDate;
  late String daysJson; // Serialized List<Day>
  late DateTime createdAt;
  late DateTime updatedAt;
  late int tokenUsage;
}
```

#### ChatMessage Collection
```dart
@collection
class ChatMessageModel {
  Id id = Isar.autoIncrement;
  late String itineraryId;
  late String content;
  @enumerated
  late MessageType type;
  late DateTime timestamp;
  late bool isStreaming;
  int? tokenCount;
}
```

## Error Handling

### Error Types and Handling Strategy

#### Network Errors
- **Connection Timeout**: Show retry button with exponential backoff
- **No Internet**: Switch to offline mode, show cached content
- **Server Errors (5xx)**: Display generic server error with retry option

#### API Errors
- **401 Unauthorized**: Show authentication error, redirect to settings
- **429 Rate Limited**: Display rate limit message with retry timer
- **400 Bad Request**: Log error, request new response from AI
- **JSON Parse Errors**: Validate schema, request regeneration if invalid

#### Local Storage Errors
- **Database Corruption**: Attempt recovery, fallback to fresh install
- **Storage Full**: Show storage management options
- **Permission Denied**: Request appropriate permissions

### Error Recovery Mechanisms

```dart
class ErrorHandler {
  static Future<T> withRetry<T>(
    Future<T> Function() operation, {
    int maxRetries = 3,
    Duration delay = const Duration(seconds: 1),
  });
  
  static void handleStreamError(
    Object error,
    StackTrace stackTrace,
    Function(String) onError,
  );
  
  static String getErrorMessage(Exception error);
}
```

## Testing Strategy

### Unit Testing
- **Repository Tests**: Mock external dependencies, test data transformations
- **Use Case Tests**: Test business logic with mocked repositories
- **Entity Tests**: Validate serialization/deserialization
- **Utility Tests**: Test helper functions and extensions

### Widget Testing
- **Chat Screen**: Test message sending, streaming display, error states
- **Home Screen**: Test itinerary list, navigation, offline indicators
- **Itinerary Detail**: Test activity display, map integration, save functionality

### Integration Testing
- **End-to-End Flow**: Test complete user journey from prompt to saved itinerary
- **Offline Scenarios**: Test app behavior without network connectivity
- **Error Scenarios**: Test various error conditions and recovery

### Mock Strategy
```dart
// Mock AI Agent Repository
class MockAIAgentRepository extends Mock implements AIAgentRepository {
  @override
  Stream<String> generateItinerary({
    required String prompt,
    String? previousItinerary,
    List<ChatMessage>? chatHistory,
  }) {
    return Stream.fromIterable([
      '{"title": "Test Trip",',
      '"startDate": "2025-04-10",',
      '"endDate": "2025-04-15",',
      '"days": []}'
    ]);
  }
}
```

### Test Coverage Requirements
- **Minimum Coverage**: 60%
- **Critical Paths**: 90% (chat flow, save/load, error handling)
- **UI Components**: 70% (widget tests for key screens)
- **Business Logic**: 85% (use cases and entities)

## UI/UX Design Implementation

### Design System (Based on Figma)

#### Color Palette (From Figma Design)
```dart
class AppColors {
  // Primary colors from Figma
  static const primary = Color(0xFF065F46); // rgb(6, 95, 70) - Dark green from design
  static const primaryButton = Color(0xFF065F46); // Button background color
  static const primaryText = Color(0xFF065F46); // Primary text color
  
  // Background colors
  static const background = Color(0xFFFFFAF7); // rgb(255, 250, 247) - Warm background
  static const cardBackground = Color(0xFFFFFFFF); // White cards
  
  // Text colors
  static const textPrimary = Color(0xFF0A0A0A); // Black text
  static const textSecondary = Color(0xFF6B7280); // Gray text
  static const buttonText = Color(0xFFFFFAF7); // Light text on dark buttons
  
  // Accent colors for saved itineraries
  static const accentGreen = Color(0xFF35AF8C); // rgb(53, 175, 140) - Green dot
  static const accentOrange = Color(0xFFF0873A); // Orange gradient
  static const accentBlue = Color(0xFF8366F3); // Blue gradient
  
  // Gradients for cards
  static const gradientColors = [
    Color(0x33F0873A), // Orange with opacity
    Color(0x3359968E), // Green with opacity  
    Color(0x338366F3), // Blue with opacity
  ];
}
```

#### Typography (From Figma Design)
```dart
class AppTextStyles {
  // Header greeting - "Hey Shubham 👋"
  static const headerGreeting = TextStyle(
    fontFamily: 'Inter',
    fontSize: 24,
    fontWeight: FontWeight.w700, // Bold
    color: AppColors.primaryText,
    letterSpacing: 0.0,
    height: 1.0, // lineHeightPx: 24.0
  );
  
  // Section headers - "Offline Saved Itineraries"
  static const sectionHeader = TextStyle(
    fontFamily: 'Inter',
    fontSize: 18,
    fontWeight: FontWeight.w500, // Medium
    color: AppColors.textPrimary,
    letterSpacing: 0.0,
    height: 1.33, // lineHeightPx: 24.0
  );
  
  // Button text - "Create My Itinerary"
  static const buttonText = TextStyle(
    fontFamily: 'Inter',
    fontSize: 18,
    fontWeight: FontWeight.w600, // SemiBold
    color: AppColors.buttonText,
    letterSpacing: -0.09,
    height: 1.2, // lineHeightPercent: 120%
  );
  
  // Chat input text
  static const chatInput = TextStyle(
    fontFamily: 'Inter',
    fontSize: 16,
    fontWeight: FontWeight.w500, // Medium
    color: AppColors.textPrimary,
    letterSpacing: -0.08,
    height: 1.5, // lineHeightUnit: PIXELS, 150%
  );
  
  // Itinerary card text
  static const cardText = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    fontWeight: FontWeight.w500, // Medium
    color: AppColors.textPrimary,
    letterSpacing: -0.07,
    height: 1.2, // lineHeightPercent: 120%
  );
  
  // Avatar text
  static const avatarText = TextStyle(
    fontFamily: 'Inter',
    fontSize: 20,
    fontWeight: FontWeight.w500, // Medium
    color: Colors.white,
    letterSpacing: 0.0,
    height: 1.2,
  );
}
```

#### Component Specifications

##### Home Screen Components

###### Header Component
```dart
class HomeHeader extends StatelessWidget {
  final String userName;
  
  // Layout: Horizontal with greeting text and circular avatar
  // Greeting: "Hey {userName} 👋" with Inter Bold 24px
  // Avatar: 40x40 circular with user initial, dark green background
  // Positioned at top with proper safe area padding
}
```

###### Create Itinerary Button
```dart
class CreateItineraryButton extends StatelessWidget {
  final VoidCallback onPressed;
  
  // Design specs from Figma:
  // - Size: 339x49px with 16px corner radius
  // - Background: Dark green (#065F46)
  // - Text: "Create My Itinerary" in Inter SemiBold 18px
  // - Multiple drop shadows for depth effect
  // - Inner shadow for pressed state
  // - Padding: 16px horizontal, 14px vertical
}
```

###### Chat Input Bubble
```dart
class ChatInputBubble extends StatelessWidget {
  final String text;
  final bool hasMicrophone;
  
  // Design specs from Figma:
  // - Size: 339x171px with 16px corner radius
  // - Background: White with gradient border
  // - Text: Inter Medium 16px with -0.08 letter spacing
  // - Microphone icon: 28x28px in top right
  // - Multiple layered drop shadows
  // - Example text: "7 days in Bali next April, 3 people, mid-range budget..."
}
```

###### Saved Itinerary Card
```dart
class SavedItineraryCard extends StatelessWidget {
  final Itinerary itinerary;
  
  // Design specs from Figma:
  // - Size: 338x41px with 16px corner radius
  // - Background: White with gradient border
  // - Status dot: 10x10px circle in green (#35AF8C)
  // - Text: Inter Medium 14px with -0.07 letter spacing
  // - Padding: 16px horizontal, 12px vertical
  // - Multiple drop shadows matching input bubble
  // - Truncated text with "..." for overflow
}
```

##### Chat Screen Components

###### Streaming Chat Bubble
```dart
class StreamingChatBubble extends StatefulWidget {
  final Stream<String> textStream;
  final bool isUser;
  
  // User messages: Right-aligned with different styling
  // AI messages: Left-aligned with typewriter effect
  // Implements character-by-character streaming
  // Matches ChatGPT-style appearance with cursor animation
}
```

###### Itinerary Display Card
```dart
class ItineraryDisplayCard extends StatelessWidget {
  final Itinerary itinerary;
  
  // Structured display of generated itinerary
  // Day-by-day breakdown with activities
  // Time-based layout with visual timeline
  // Tappable locations for map integration
  // Save button at bottom
}
```

### Animation and Transitions

#### Streaming Text Animation
- **Typewriter Effect**: Characters appear sequentially with cursor
- **Timing**: 50ms per character for natural reading pace
- **Cursor**: Blinking cursor at end of current text

#### Screen Transitions
- **Navigation**: Slide transitions between screens
- **Modal Overlays**: Fade in/out for debug overlay and error dialogs
- **List Updates**: Animated insertions for new itineraries

#### Loading States
- **Shimmer Effects**: For loading itinerary cards
- **Progress Indicators**: For API calls and saving operations
- **Skeleton Screens**: While loading chat history

### Screen Layout Specifications (From Figma)

#### Home Screen Layout
```
┌─────────────────────────────────────────────────────────────┐
│ Safe Area Top (62px from top)                              │
│                                                             │
│ ┌─────────────────────────────────────────────────────────┐ │
│ │ Header (393x59px)                                       │ │
│ │ ├─ "Hey Shubham 👋" (Inter Bold 24px)                  │ │
│ │ └─ Avatar (40x40px circle, right aligned)              │ │
│ └─────────────────────────────────────────────────────────┘ │
│                                                             │
│ ┌─────────────────────────────────────────────────────────┐ │
│ │ Chat Input Bubble (339x171px)                           │ │
│ │ ├─ Sample text with microphone icon                     │ │
│ │ └─ Multiple drop shadows for depth                      │ │
│ └─────────────────────────────────────────────────────────┘ │
│                                                             │
│ ┌─────────────────────────────────────────────────────────┐ │
│ │ Create Button (339x49px)                                │ │
│ │ └─ "Create My Itinerary" (Dark green background)        │ │
│ └─────────────────────────────────────────────────────────┘ │
│                                                             │
│ ┌─────────────────────────────────────────────────────────┐ │
│ │ Section Header (338x24px)                               │ │
│ │ └─ "Offline Saved Itineraries" (Inter Medium 18px)     │ │
│ └─────────────────────────────────────────────────────────┘ │
│                                                             │
│ ┌─────────────────────────────────────────────────────────┐ │
│ │ Saved Itinerary Cards (338x41px each)                   │ │
│ │ ├─ Green status dot + truncated text                    │ │
│ │ └─ Gradient borders with drop shadows                   │ │
│ └─────────────────────────────────────────────────────────┘ │
│                                                             │
│ Home Indicator (139x5px, bottom center)                    │
└─────────────────────────────────────────────────────────────┘
```

#### Design System Constants
```dart
class DesignConstants {
  // Screen dimensions (from Figma)
  static const double screenWidth = 393.0;
  static const double screenHeight = 852.0;
  
  // Spacing
  static const double horizontalPadding = 32.0; // (454-393)/2 + 16
  static const double verticalSpacing = 24.0;
  static const double cardSpacing = 16.0;
  
  // Component sizes
  static const double buttonHeight = 49.0;
  static const double buttonWidth = 339.0;
  static const double cardHeight = 41.0;
  static const double avatarSize = 40.0;
  static const double statusDotSize = 10.0;
  
  // Corner radius
  static const double cardRadius = 16.0;
  static const double buttonRadius = 16.0;
  static const double avatarRadius = 480.0; // Fully circular
  
  // Shadows (multiple layers from Figma)
  static const List<BoxShadow> cardShadows = [
    BoxShadow(
      color: Color(0x1A6B7F9D), // rgba(107, 127, 157, 0.1)
      offset: Offset(0, 12),
      blurRadius: 27,
    ),
    BoxShadow(
      color: Color(0x17D8BB9D), // rgba(216, 187, 157, 0.09)
      offset: Offset(0, 49),
      blurRadius: 49,
    ),
    BoxShadow(
      color: Color(0x0DA2C1AB), // rgba(162, 193, 171, 0.05)
      offset: Offset(0, 109),
      blurRadius: 66,
    ),
  ];
  
  static const List<BoxShadow> buttonShadows = [
    BoxShadow(
      color: Color(0x409A6AD6), // Purple shadow with opacity
      offset: Offset(0, 12),
      blurRadius: 32,
      spreadRadius: 3,
    ),
  ];
}
```

### Responsive Design
- **Mobile First**: Optimized for 393x852px mobile viewport
- **Safe Areas**: Proper handling of notches and system UI (62px top offset)
- **Keyboard Handling**: Smooth keyboard appearance/dismissal in chat
- **Orientation**: Portrait-focused design with landscape support
- **Component Scaling**: Maintains aspect ratios across different screen sizes

This design accurately reflects the Figma specifications with precise measurements, colors, typography, and shadow effects to ensure pixel-perfect implementation of the Smart Trip Planner interface.