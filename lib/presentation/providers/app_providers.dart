import 'package:flutter_riverpod/flutter_riverpod.dart';

// Temporarily simplified providers to fix compilation errors
// This allows the Home Screen to run while other components are being fixed

// Simple state provider for demonstration
final homeScreenStateProvider = StateProvider<String>((ref) => 'Home Screen Ready');

// TODO: Re-implement full providers once repository issues are resolved