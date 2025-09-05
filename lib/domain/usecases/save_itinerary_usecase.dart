import 'package:uuid/uuid.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/result.dart';
import '../entities/entities.dart';
import '../repositories/repositories.dart';

/// Use case for saving itineraries to local storage with validation
class SaveItineraryUseCase {
  final LocalRepository _localRepository;
  final Uuid _uuid = const Uuid();

  SaveItineraryUseCase(this._localRepository);

  /// Execute the use case to save an itinerary
  Future<Result<Itinerary>> execute(Itinerary itinerary) async {
    try {
      // Validate itinerary before saving
      final validationResult = _validateItinerary(itinerary);
      if (validationResult.isFailure) {
        return Result.failure(validationResult.failure!);
      }

      // Prepare itinerary for saving
      final itineraryToSave = _prepareItineraryForSaving(itinerary);

      // Check if itinerary already exists
      final exists = await _localRepository.itineraryExists(itineraryToSave.id);
      
      // Save or update itinerary
      final saveResult = exists 
          ? await _localRepository.updateItinerary(itineraryToSave)
          : await _localRepository.saveItinerary(itineraryToSave);

      if (saveResult.isFailure) {
        return Result.failure(saveResult.failure!);
      }

      return Result.success(itineraryToSave);
    } catch (error) {
      return Result.failure(
        Failure.unknown(
          message: 'Failed to save itinerary: $error',
          error: error,
        ),
      );
    }
  }

  /// Prepare itinerary for saving by ensuring proper IDs and timestamps
  Itinerary _prepareItineraryForSaving(Itinerary itinerary) {
    final now = DateTime.now();
    
    return itinerary.copyWith(
      id: itinerary.id.isEmpty ? _uuid.v4() : itinerary.id,
      updatedAt: now,
      createdAt: itinerary.createdAt.millisecondsSinceEpoch == 0 ? now : itinerary.createdAt,
    );
  }

  /// Validate itinerary data
  Result<void> _validateItinerary(Itinerary itinerary) {
    final errors = <String, String>{};

    // Validate title
    if (itinerary.title.trim().isEmpty) {
      errors['title'] = 'Title is required';
    }

    // Validate days
    if (itinerary.days.isEmpty) {
      errors['days'] = 'At least one day is required';
    }

    // Validate date range
    if (itinerary.startDate.isAfter(itinerary.endDate)) {
      errors['dates'] = 'Start date cannot be after end date';
    }

    // Validate activities
    for (int i = 0; i < itinerary.days.length; i++) {
      final day = itinerary.days[i];
      
      if (day.items.isEmpty) {
        errors['day_${i}_activities'] = 'Day ${i + 1} must have at least one activity';
      }

      for (int j = 0; j < day.items.length; j++) {
        final activity = day.items[j];
        
        if (activity.activity.trim().isEmpty) {
          errors['day_${i}_activity_${j}_name'] = 'Activity name is required';
        }

        if (!activity.hasValidCoordinates) {
          errors['day_${i}_activity_${j}_location'] = 'Invalid coordinates format';
        }

        // Validate time format
        if (!_isValidTimeFormat(activity.time)) {
          errors['day_${i}_activity_${j}_time'] = 'Invalid time format (use HH:MM)';
        }
      }
    }

    if (errors.isNotEmpty) {
      return Result.failure(
        Failure.validation(
          message: 'Itinerary validation failed',
          fieldErrors: errors,
        ),
      );
    }

    return const Result.success(null);
  }

  /// Validate time format (HH:MM)
  bool _isValidTimeFormat(String time) {
    final timeRegex = RegExp(r'^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$');
    return timeRegex.hasMatch(time);
  }
}