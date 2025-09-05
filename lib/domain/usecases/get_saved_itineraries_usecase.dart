import '../../core/errors/failures.dart';
import '../../core/utils/result.dart';
import '../entities/entities.dart';
import '../repositories/repositories.dart';

/// Sort options for saved itineraries
enum ItinerarySortOption {
  dateCreatedDesc,
  dateCreatedAsc,
  startDateDesc,
  startDateAsc,
  titleAsc,
  titleDesc,
}

/// Filter options for saved itineraries
class ItineraryFilter {
  const ItineraryFilter({
    this.startDateFrom,
    this.startDateTo,
    this.minDays,
    this.maxDays,
    this.searchQuery,
  });

  final DateTime? startDateFrom;
  final DateTime? startDateTo;
  final int? minDays;
  final int? maxDays;
  final String? searchQuery;

  bool matches(Itinerary itinerary) {
    // Date range filter
    if (startDateFrom != null && itinerary.startDate.isBefore(startDateFrom!)) {
      return false;
    }
    if (startDateTo != null && itinerary.startDate.isAfter(startDateTo!)) {
      return false;
    }

    // Duration filter
    final duration = itinerary.durationInDays;
    if (minDays != null && duration < minDays!) {
      return false;
    }
    if (maxDays != null && duration > maxDays!) {
      return false;
    }

    // Search query filter
    if (searchQuery != null && searchQuery!.isNotEmpty) {
      final query = searchQuery!.toLowerCase();
      final titleMatch = itinerary.title.toLowerCase().contains(query);
      final summaryMatch = itinerary.summary.toLowerCase().contains(query);
      
      // Search in day summaries and activities
      final contentMatch = itinerary.days.any((day) =>
          day.summary.toLowerCase().contains(query) ||
          day.items.any((activity) =>
              activity.activity.toLowerCase().contains(query)));

      if (!titleMatch && !summaryMatch && !contentMatch) {
        return false;
      }
    }

    return true;
  }
}

/// Use case for retrieving saved itineraries with filtering and sorting
class GetSavedItinerariesUseCase {
  final LocalRepository _localRepository;

  GetSavedItinerariesUseCase(this._localRepository);

  /// Execute the use case to get saved itineraries
  Future<Result<List<Itinerary>>> execute({
    ItineraryFilter? filter,
    ItinerarySortOption sortOption = ItinerarySortOption.dateCreatedDesc,
  }) async {
    try {
      // Get all itineraries from local storage
      final allItineraries = await _localRepository.getAllItineraries();

      // Apply filter if provided
      var filteredItineraries = allItineraries;
      if (filter != null) {
        filteredItineraries = allItineraries
            .where((itinerary) => filter.matches(itinerary))
            .toList();
      }

      // Apply sorting
      _sortItineraries(filteredItineraries, sortOption);

      return Result.success(filteredItineraries);
    } catch (error) {
      return Result.failure(
        Failure.unknown(
          message: 'Failed to get saved itineraries: $error',
          error: error,
        ),
      );
    }
  }

  /// Get a specific itinerary by ID
  Future<Result<Itinerary?>> getById(String id) async {
    try {
      final itinerary = await _localRepository.getItinerary(id);
      return Result.success(itinerary);
    } catch (error) {
      return Result.failure(
        Failure.unknown(
          message: 'Failed to get itinerary: $error',
          error: error,
        ),
      );
    }
  }

  /// Delete an itinerary by ID
  Future<Result<void>> deleteById(String id) async {
    try {
      return await _localRepository.deleteItinerary(id);
    } catch (error) {
      return Result.failure(
        Failure.unknown(
          message: 'Failed to delete itinerary: $error',
          error: error,
        ),
      );
    }
  }

  /// Get database statistics
  Future<Result<Map<String, dynamic>>> getDatabaseStats() async {
    try {
      final stats = await _localRepository.getDatabaseStats();
      return Result.success(stats);
    } catch (error) {
      return Result.failure(
        Failure.unknown(
          message: 'Failed to get database stats: $error',
          error: error,
        ),
      );
    }
  }

  /// Sort itineraries based on the specified option
  void _sortItineraries(List<Itinerary> itineraries, ItinerarySortOption sortOption) {
    switch (sortOption) {
      case ItinerarySortOption.dateCreatedDesc:
        itineraries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case ItinerarySortOption.dateCreatedAsc:
        itineraries.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case ItinerarySortOption.startDateDesc:
        itineraries.sort((a, b) => b.startDate.compareTo(a.startDate));
        break;
      case ItinerarySortOption.startDateAsc:
        itineraries.sort((a, b) => a.startDate.compareTo(b.startDate));
        break;
      case ItinerarySortOption.titleAsc:
        itineraries.sort((a, b) => a.title.compareTo(b.title));
        break;
      case ItinerarySortOption.titleDesc:
        itineraries.sort((a, b) => b.title.compareTo(a.title));
        break;
    }
  }
}