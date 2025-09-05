import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/utils/logger.dart';
import '../../core/constants/app_constants.dart';
import '../models/itinerary_model.dart';
import '../models/chat_message_model.dart';

/// Local database service using Isar
class LocalDatabase {
  static LocalDatabase? _instance;
  static Isar? _isar;

  LocalDatabase._();

  /// Singleton instance
  static LocalDatabase get instance {
    _instance ??= LocalDatabase._();
    return _instance!;
  }

  /// Get Isar database instance
  Future<Isar> get database async {
    if (_isar != null) return _isar!;
    
    _isar = await _initDatabase();
    return _isar!;
  }

  /// Initialize Isar database
  Future<Isar> _initDatabase() async {
    try {
      AppLogger.info('Initializing Isar database');
      
      final dir = await getApplicationDocumentsDirectory();
      
      final isar = await Isar.open(
        [
          ItineraryModelSchema,
          ChatMessageModelSchema,
        ],
        directory: dir.path,
        name: AppConstants.databaseName,
      );
      
      AppLogger.info('Isar database initialized successfully');
      return isar;
    } catch (error) {
      AppLogger.error('Failed to initialize Isar database', error);
      rethrow;
    }
  }

  /// Close database connection
  Future<void> close() async {
    if (_isar != null) {
      AppLogger.info('Closing Isar database');
      await _isar!.close();
      _isar = null;
    }
  }

  /// Clear all data from database
  Future<void> clearAll() async {
    try {
      final isar = await database;
      AppLogger.warning('Clearing all database data');
      
      await isar.writeTxn(() async {
        await isar.clear();
      });
      
      AppLogger.info('Database cleared successfully');
    } catch (error) {
      AppLogger.error('Failed to clear database', error);
      rethrow;
    }
  }

  /// Get database statistics
  Future<Map<String, dynamic>> getStats() async {
    try {
      final isar = await database;
      
      final itinerariesCount = await isar.itineraryModels.count();
      final messagesCount = await isar.chatMessageModels.count();
      
      // Get database size (approximate)
      final size = await isar.getSize();
      final sizeInMB = (size / (1024 * 1024)).toStringAsFixed(2);
      
      return {
        'itineraries_count': itinerariesCount,
        'messages_count': messagesCount,
        'database_size': '${sizeInMB} MB',
        'collections': [
          'ItineraryModel',
          'ChatMessageModel',
        ],
      };
    } catch (error) {
      AppLogger.error('Failed to get database stats', error);
      return {};
    }
  }

  /// Perform database migration if needed
  Future<void> migrate() async {
    try {
      final isar = await database;
      AppLogger.info('Checking for database migrations');
      
      // TODO: Implement migration logic when schema changes
      // For now, just log the current version
      AppLogger.info('Database version: ${AppConstants.databaseVersion}');
    } catch (error) {
      AppLogger.error('Database migration failed', error);
      rethrow;
    }
  }

  /// Backup database to external storage
  Future<String?> backup() async {
    try {
      AppLogger.info('Creating database backup');
      
      // TODO: Implement backup functionality
      // This would export data to JSON or copy the database file
      
      return null;
    } catch (error) {
      AppLogger.error('Database backup failed', error);
      return null;
    }
  }

  /// Restore database from backup
  Future<bool> restore(String backupPath) async {
    try {
      AppLogger.info('Restoring database from backup: $backupPath');
      
      // TODO: Implement restore functionality
      
      return false;
    } catch (error) {
      AppLogger.error('Database restore failed', error);
      return false;
    }
  }
}