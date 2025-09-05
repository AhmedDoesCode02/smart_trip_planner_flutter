import 'package:flutter/material.dart';

/// Shadow definitions matching Figma drop shadows
class AppShadows {
  AppShadows._();

  // Shadows (multiple layers from Figma)
  static const List<BoxShadow> cardShadows = [
    BoxShadow(
      color: Color(0x1A6B7F9D), // rgba(107, 127, 157, 0.1)
      offset: Offset(0, 12),
      blurRadius: 27,
      spreadRadius: 0,
    ),
    BoxShadow(
      color: Color(0x17D8BB9D), // rgba(216, 187, 157, 0.09)
      offset: Offset(0, 49),
      blurRadius: 49,
      spreadRadius: 0,
    ),
    BoxShadow(
      color: Color(0x0DA2C1AB), // rgba(162, 193, 171, 0.05)
      offset: Offset(0, 109),
      blurRadius: 66,
      spreadRadius: 0,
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

  // Additional shadow variations
  static const List<BoxShadow> lightShadows = [
    BoxShadow(
      color: Color(0x0F000000), // rgba(0, 0, 0, 0.06)
      offset: Offset(0, 2),
      blurRadius: 8,
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> mediumShadows = [
    BoxShadow(
      color: Color(0x1A000000), // rgba(0, 0, 0, 0.1)
      offset: Offset(0, 4),
      blurRadius: 16,
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> heavyShadows = [
    BoxShadow(
      color: Color(0x26000000), // rgba(0, 0, 0, 0.15)
      offset: Offset(0, 8),
      blurRadius: 24,
      spreadRadius: 0,
    ),
  ];

  // Chat bubble shadows
  static const List<BoxShadow> chatBubbleShadows = [
    BoxShadow(
      color: Color(0x0A000000), // rgba(0, 0, 0, 0.04)
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
    ),
  ];

  // Modal and overlay shadows
  static const List<BoxShadow> modalShadows = [
    BoxShadow(
      color: Color(0x33000000), // rgba(0, 0, 0, 0.2)
      offset: Offset(0, 16),
      blurRadius: 32,
      spreadRadius: 0,
    ),
  ];

  // Floating action button shadows
  static const List<BoxShadow> fabShadows = [
    BoxShadow(
      color: Color(0x1F000000), // rgba(0, 0, 0, 0.12)
      offset: Offset(0, 6),
      blurRadius: 20,
      spreadRadius: 0,
    ),
  ];
}