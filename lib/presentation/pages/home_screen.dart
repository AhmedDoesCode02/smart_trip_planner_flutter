import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/design_constants.dart';
import '../widgets/chat_input_bubble.dart';
import '../widgets/create_itinerary_button.dart';
import '../widgets/home_header.dart';
import '../widgets/saved_itineraries_list.dart';

/// Home screen with responsive layout matching Figma design (393x852px)
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: DesignConstants.screenPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top spacing to match Figma safe area offset
                const SizedBox(height: DesignConstants.safeAreaTop - 44), // Subtract default safe area
                
                // Header with greeting and avatar
                HomeHeader(userName: 'Shubham'),
                
                SizedBox(height: DesignConstants.verticalSpacing),
                
                // Chat input bubble with sample text
                ChatInputBubble(),
                
                SizedBox(height: DesignConstants.cardSpacing),
                
                // Create itinerary button
                CreateItineraryButton(),
                
                SizedBox(height: DesignConstants.verticalSpacing),
                
                // Saved itineraries section
                SavedItinerariesList(),
                
                // Bottom spacing for home indicator
                SizedBox(height: DesignConstants.verticalSpacing),
              ],
            ),
          ),
        ),
      ),
    );
  }
}