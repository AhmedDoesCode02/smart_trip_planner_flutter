import 'package:flutter/material.dart';

/// App color palette based on Figma design specifications
class AppColors {
  AppColors._();

  // Primary colors from Figma
  static const Color primary = Color(0xFF065F46); // rgb(6, 95, 70) - Dark green from design
  static const Color primaryButton = Color(0xFF065F46); // Button background color
  static const Color primaryText = Color(0xFF065F46); // Primary text color

  // Background colors
  static const Color background = Color(0xFFFFFAF7); // rgb(255, 250, 247) - Warm background
  static const Color cardBackground = Color(0xFFFFFFFF); // White cards

  // Text colors
  static const Color textPrimary = Color(0xFF0A0A0A); // Black text
  static const Color textSecondary = Color(0xFF6B7280); // Gray text
  static const Color buttonText = Color(0xFFFFFAF7); // Light text on dark buttons

  // Accent colors for saved itineraries
  static const Color accentGreen = Color(0xFF35AF8C); // rgb(53, 175, 140) - Green dot
  static const Color accentOrange = Color(0xFFF0873A); // Orange gradient
  static const Color accentBlue = Color(0xFF8366F3); // Blue gradient

  // Gradients for cards
  static const List<Color> gradientColors = [
    Color(0x33F0873A), // Orange with opacity
    Color(0x3359968E), // Green with opacity
    Color(0x338366F3), // Blue with opacity
  ];

  // Status colors
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);

  // Neutral colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Colors.transparent;
}