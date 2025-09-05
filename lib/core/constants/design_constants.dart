import 'package:flutter/material.dart';

/// Design constants based on Figma specifications
class DesignConstants {
  DesignConstants._();

  // Screen dimensions (from Figma)
  static const double screenWidth = 393.0;
  static const double screenHeight = 852.0;

  // Spacing
  static const double horizontalPadding = 32.0; // (454-393)/2 + 16
  static const double verticalSpacing = 24.0;
  static const double cardSpacing = 16.0;
  static const double smallSpacing = 8.0;
  static const double mediumSpacing = 16.0;
  static const double largeSpacing = 24.0;
  static const double extraLargeSpacing = 32.0;

  // Component sizes
  static const double buttonHeight = 49.0;
  static const double buttonWidth = 339.0;
  static const double cardHeight = 41.0;
  static const double avatarSize = 40.0;
  static const double statusDotSize = 10.0;
  static const double microphoneIconSize = 28.0;
  static const double chatInputHeight = 171.0;
  static const double chatInputWidth = 339.0;

  // Corner radius
  static const double cardRadius = 16.0;
  static const double buttonRadius = 16.0;
  static const double avatarRadius = 480.0; // Fully circular
  static const double smallRadius = 8.0;
  static const double mediumRadius = 12.0;
  static const double largeRadius = 20.0;

  // Padding and margins
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(horizontal: 32.0);
  static const EdgeInsets cardPadding = EdgeInsets.all(16.0);
  static const EdgeInsets buttonPadding = EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0);
  static const EdgeInsets smallPadding = EdgeInsets.all(8.0);
  static const EdgeInsets mediumPadding = EdgeInsets.all(16.0);
  static const EdgeInsets largePadding = EdgeInsets.all(24.0);

  // Safe area offsets (from Figma)
  static const double safeAreaTop = 62.0;
  static const double homeIndicatorHeight = 5.0;
  static const double homeIndicatorWidth = 139.0;

  // Animation durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);
  static const Duration typewriterDelay = Duration(milliseconds: 50);

  // Elevation and depth
  static const double cardElevation = 4.0;
  static const double buttonElevation = 8.0;
  static const double modalElevation = 16.0;

  // Border widths
  static const double thinBorder = 1.0;
  static const double mediumBorder = 2.0;
  static const double thickBorder = 4.0;

  // Icon sizes
  static const double smallIcon = 16.0;
  static const double mediumIcon = 24.0;
  static const double largeIcon = 32.0;
  static const double extraLargeIcon = 48.0;

  // Chat specific constants
  static const double chatBubbleMaxWidth = 280.0;
  static const double chatBubblePadding = 12.0;
  static const double chatMessageSpacing = 8.0;

  // Itinerary card constants
  static const double itineraryCardWidth = 338.0;
  static const double itineraryCardHeight = 41.0;
  static const double itineraryCardRadius = 16.0;

  // Loading and progress
  static const double progressIndicatorSize = 24.0;
  static const double loadingSpinnerSize = 32.0;
}