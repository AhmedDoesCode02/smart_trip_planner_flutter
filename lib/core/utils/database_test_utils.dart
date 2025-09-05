import 'package:isar/isar.dart';
import '../../data/models/itinerary_model.dart';
import '../../data/models/chat_message_model.dart';
import '../../data/datasources/local_database.dart';
import 'logger.dart';

/// Utilities for testing database operations
class DatabaseTestUtils {
  DatabaseTestUtils._();

  /// Create a test database instance
  static Future<Isar> createTestDatabase() async {
    AppLogger.debug('Creating test database');
    
    return await Isar.openSync(
      [
        ItineraryModelSchema,
        ChatMessageModelSchema,
      ],
      directory: '', // In-memory database
      name: 'test_database',
    );
  }

  /// Populate database with sample data for testing
  static Future<void> populateTestData(Isar isar) async {
    AppLogger.debug('Populating test data');
    
    await isar.writeTxn(() async {
      // Add sample itineraries
      final itinerary1 = ItineraryModel.fromDomain(
        'test-1',
        'Test Tokyo Trip',
        DateTime(2025, 4, 10),
        DateTime(2025, 4, 15),
        '[]', // Empty days for now
        DateTime.now().subtract(const Duration(days: 5)),
        DateTime.now().subtract(const Duration(days: 5)),
        250,
      );

      final itinerary2 = ItineraryModel.fromDomain(
        'test-2',
        'Test Bali Trip',
        DateTime(2025, 5, 1),
        DateTime(2025, 5, 7),
        '[]', // Empty days for now
        DateTime.now().subtract(const Duration(days: 2)),
        DateTime.now().subtract(const Duration(days: 2)),
        180,
      );

      await isar.itineraryModels.putAll([itinerary1, itinerary2]);

      // Add sample chat messages
      final message1 = ChatMessageModel.fromDomain(
        'msg-1',
        'test-1',
        'Hello, I want to plan a trip to Tokyo',
        MessageTypeModel.user,
        DateTime.now().subtract(const Duration(minutes: 10)),
        false,
        null,
      );

      final message2 = ChatMessageModel.fromDomain(
        'msg-2',
        'test-1',
        'I\'d be happy to help you plan your Tokyo trip!',
        MessageTypeModel.assistant,
        DateTime.now().subtract(const Duration(minutes: 9)),
        false,
        150,
      );

      await isar.chatMessageModels.putAll([message1, message2]);
    });

    AppLogger.info('Test data populated successfully');
  }

  /// Clear all test data
  static Future<void> clearTestData(Isar isar) async {
    AppLogger.debug('Clearing test data');
    
    await isar.writeTxn(() async {
      await isar.clear();
    });
  }

  /// Verify database integrity
  static Future<bool> verifyDatabaseIntegrity(Isar isar) async {
    try {
      AppLogger.debug('Verifying database integrity');
      
      // Check if collections exist and are accessible
      final itinerariesCount = await isar.itineraryModels.count();
      final messagesCount = await isar.chatMessageModels.count();
      
      AppLogger.debug('Database integrity check: $itinerariesCount itineraries, $messagesCount messages');
      
      // Perform basic queries to ensure database is working
      final firstItinerary = await isar.itineraryModels.where().findFirst();
      final firstMessage = await isar.chatMessageModels.where().findFirst();
      
      AppLogger.info('Database integrity verified successfully');
      return true;
    } catch (error) {
      AppLogger.error('Database integrity check failed', error);
      return false;
    }
  }

  /// Generate performance test data
  static Future<void> generatePerformanceTestData(Isar isar, int count) async {
    AppLogger.info('Generating $count performance test records');
    
    await isar.writeTxn(() async {
      final itineraries = <ItineraryModel>[];
      final messages = <ChatMessageModel>[];
      
      for (int i = 0; i < count; i++) {
        final itinerary = ItineraryModel.fromDomain(
          'perf-test-$i',
          'Performance Test Trip $i',
          DateTime.now().add(Duration(days: i)),
          DateTime.now().add(Duration(days: i + 5)),
          '[]',
          DateTime.now(),
          DateTime.now(),
          100 + i,
        );
        itineraries.add(itinerary);
        
        // Add 3 messages per itinerary
        for (int j = 0; j < 3; j++) {
          final message = ChatMessageModel.fromDomain(
            'perf-msg-$i-$j',
            'perf-test-$i',
            'Performance test message $j for itinerary $i',
            j % 2 == 0 ? MessageTypeModel.user : MessageTypeModel.assistant,
            DateTime.now().add(Duration(minutes: j)),
            false,
            j % 2 == 1 ? 50 + j : null,
          );
          messages.add(message);
        }
      }
      
      await isar.itineraryModels.putAll(itineraries);
      await isar.chatMessageModels.putAll(messages);
    });
    
    AppLogger.info('Performance test data generated successfully');
  }

  /// Measure query performance
  static Future<Map<String, int>> measureQueryPerformance(Isar isar) async {
    AppLogger.debug('Measuring query performance');
    
    final results = <String, int>{};
    
    // Measure itinerary queries
    var stopwatch = Stopwatch()..start();
    await isar.itineraryModels.where().findAll();
    stopwatch.stop();
    results['all_itineraries_ms'] = stopwatch.elapsedMilliseconds;
    
    // Measure filtered queries
    stopwatch = Stopwatch()..start();
    await isar.itineraryModels
        .where()
        .startDateGreaterThan(DateTime.now().subtract(const Duration(days: 30)))
        .findAll();
    stopwatch.stop();
    results['filtered_itineraries_ms'] = stopwatch.elapsedMilliseconds;
    
    // Measure message queries
    stopwatch = Stopwatch()..start();
    await isar.chatMessageModels.where().findAll();
    stopwatch.stop();
    results['all_messages_ms'] = stopwatch.elapsedMilliseconds;
    
    AppLogger.info('Query performance measured: $results');
    return results;
  }
}