import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/design_constants.dart';
import '../../domain/entities/itinerary.dart';
import 'saved_itinerary_card.dart';

/// List of saved itineraries with section header
class SavedItinerariesList extends ConsumerWidget {
  const SavedItinerariesList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // TODO: Replace with actual saved itineraries from provider
    final mockItineraries = _getMockItineraries();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        const SizedBox(
          height: 24, // Height from Figma
          child: Text(
            'Offline Saved Itineraries',
            style: AppTextStyles.sectionHeader,
          ),
        ),
        
        const SizedBox(height: DesignConstants.cardSpacing),
        
        // Itinerary cards list
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: mockItineraries.length,
          separatorBuilder: (context, index) => const SizedBox(
            height: DesignConstants.cardSpacing,
          ),
          itemBuilder: (context, index) {
            final itinerary = mockItineraries[index];
            return SavedItineraryCard(
              itinerary: itinerary,
              onTap: () => _navigateToItineraryDetail(context, itinerary),
            );
          },
        ),
      ],
    );
  }

  void _navigateToItineraryDetail(BuildContext context, Itinerary itinerary) {
    // TODO: Navigate to itinerary detail screen
    debugPrint('Navigate to itinerary detail: ${itinerary.title}');
  }

  List<Itinerary> _getMockItineraries() {
    // Mock data for demonstration
    return [
      Itinerary(
        id: '1',
        title: '7 Days in Bali - Temples & Beaches Adventure',
        startDate: DateTime(2025, 4, 10),
        endDate: DateTime(2025, 4, 17),
        days: const [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        tokenUsage: 1250,
      ),
      Itinerary(
        id: '2',
        title: '5 Days in Kyoto - Cultural Immersion Trip',
        startDate: DateTime(2025, 5, 15),
        endDate: DateTime(2025, 5, 20),
        days: const [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        tokenUsage: 980,
      ),
      Itinerary(
        id: '3',
        title: '10 Days in Europe - Multi-City Adventure',
        startDate: DateTime(2025, 6, 1),
        endDate: DateTime(2025, 6, 11),
        days: const [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        tokenUsage: 2100,
      ),
    ];
  }
}