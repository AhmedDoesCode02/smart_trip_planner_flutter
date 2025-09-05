import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Typography styles based on Figma design specifications
class AppTextStyles {
  AppTextStyles._();

  // Header greeting - "Hey Shubham 👋"
  static const TextStyle headerGreeting = TextStyle(
    fontFamily: 'Inter',
    fontSize: 24,
    fontWeight: FontWeight.w700, // Bold
    color: AppColors.primaryText,
    letterSpacing: 0.0,
    height: 1.0, // lineHeightPx: 24.0
  );

  // Section headers - "Offline Saved Itineraries"
  static const TextStyle sectionHeader = TextStyle(
    fontFamily: 'Inter',
    fontSize: 18,
    fontWeight: FontWeight.w500, // Medium
    color: AppColors.textPrimary,
    letterSpacing: 0.0,
    height: 1.33, // lineHeightPx: 24.0
  );

  // Button text - "Create My Itinerary"
  static const TextStyle buttonText = TextStyle(
    fontFamily: 'Inter',
    fontSize: 18,
    fontWeight: FontWeight.w600, // SemiBold
    color: AppColors.buttonText,
    letterSpacing: -0.09,
    height: 1.2, // lineHeightPercent: 120%
  );

  // Chat input text
  static const TextStyle chatInput = TextStyle(
    fontFamily: 'Inter',
    fontSize: 16,
    fontWeight: FontWeight.w500, // Medium
    color: AppColors.textPrimary,
    letterSpacing: -0.08,
    height: 1.5, // lineHeightUnit: PIXELS, 150%
  );

  // Itinerary card text
  static const TextStyle cardText = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    fontWeight: FontWeight.w500, // Medium
    color: AppColors.textPrimary,
    letterSpacing: -0.07,
    height: 1.2, // lineHeightPercent: 120%
  );

  // Avatar text
  static const TextStyle avatarText = TextStyle(
    fontFamily: 'Inter',
    fontSize: 20,
    fontWeight: FontWeight.w500, // Medium
    color: Colors.white,
    letterSpacing: 0.0,
    height: 1.2,
  );

  // Chat message text
  static const TextStyle chatMessage = TextStyle(
    fontFamily: 'Inter',
    fontSize: 16,
    fontWeight: FontWeight.w400, // Regular
    color: AppColors.textPrimary,
    letterSpacing: -0.08,
    height: 1.4,
  );

  // Itinerary title
  static const TextStyle itineraryTitle = TextStyle(
    fontFamily: 'Inter',
    fontSize: 20,
    fontWeight: FontWeight.w600, // SemiBold
    color: AppColors.textPrimary,
    letterSpacing: -0.1,
    height: 1.2,
  );

  // Activity time
  static const TextStyle activityTime = TextStyle(
    fontFamily: 'Inter',
    fontSize: 12,
    fontWeight: FontWeight.w500, // Medium
    color: AppColors.textSecondary,
    letterSpacing: 0.0,
    height: 1.33,
  );

  // Activity title
  static const TextStyle activityTitle = TextStyle(
    fontFamily: 'Inter',
    fontSize: 16,
    fontWeight: FontWeight.w500, // Medium
    color: AppColors.textPrimary,
    letterSpacing: -0.08,
    height: 1.25,
  );

  // Activity description
  static const TextStyle activityDescription = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    fontWeight: FontWeight.w400, // Regular
    color: AppColors.textSecondary,
    letterSpacing: -0.07,
    height: 1.3,
  );

  // Error text
  static const TextStyle errorText = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    fontWeight: FontWeight.w500, // Medium
    color: AppColors.error,
    letterSpacing: -0.07,
    height: 1.2,
  );

  // Caption text
  static const TextStyle caption = TextStyle(
    fontFamily: 'Inter',
    fontSize: 12,
    fontWeight: FontWeight.w400, // Regular
    color: AppColors.textSecondary,
    letterSpacing: 0.0,
    height: 1.33,
  );
}