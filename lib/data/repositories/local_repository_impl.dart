import 'dart:convert';
import 'dart:io';
import 'package:isar/isar.dart';
import 'package:uuid/uuid.dart';
import '../../core/errors/failures.dart';
import '../../core/errors/exceptions.dart';
import '../../core/utils/result.dart';
import '../../core/utils/logger.dart';
import '../../core/utils/error_handler.dart';
import '../../core/utils/error_recovery.dart';
import '../../domain/repositories/local_repository.dart';
import '../../domain/entities/entities.dart';
import '../datasources/local_database.dart';
import '../models/itinerary_model.dart';
import '../models/chat_message_model.dart';

/// Implementation of local repository using Isar database
class LocalRepositoryImpl implements LocalRepository {
  LocalRepositoryImpl({
    LocalDatabase? database,
  }) : _database = database ?? LocalDatabase.instance,
       _circuitBreaker = ErrorRecoveryManager.getCircuitBreaker('local_storage') ??
           ErrorRecoveryManager.registerCircuitBreaker('local_storage');

  final LocalDatabase _database;
  final CircuitBreaker _circuitBreaker;
  final Uuid _uuid = const Uuid();
  
  @override
  Future<Result<void>> saveItinerary(Itinerary itinerary) async {
    return _executeWithErrorHandling(() async {
      AppLogger.info('Saving itinerary: ${itinerary.title}');
      
      final isar = await _database.database;
      
      // Serialize days to JSON
      final daysJson = jsonEncode(
        itinerary.days.map((day) => _dayToJson(day)).toList(),
      );
      
      // Create or update itinerary model
      final model = ItineraryModel.fromDomain(
        itinerary.id,
        itinerary.title,
        itinerary.startDate,
        itinerary.endDate,
        daysJson,
        itinerary.createdAt,
        DateTime.now(), // Update timestamp
        itinerary.tokenUsage,
      );
      
      await isar.writeTxn(() async {
        // Check if itinerary already exists
        final existing = await isar.itineraryModels
            .filter()
            .itineraryIdEqualTo(itinerary.id)
            .findFirst();
        
        if (existing != null) {
          // Update existing
          model.id = existing.id;
        }
        
        await isar.itineraryModels.put(model);
      });
      
      AppLogger.info('Itinerary saved successfully: ${itinerary.id}');
      return const Result.success(null);
    });
  }

  @override
  Future<List<Itinerary>> getAllItineraries() async {
    try {
      AppLogger.debug('Loading all itineraries');
      
      final isar = await _database.database;
      
      final models = await isar.itineraryModels
          .where()
          .sortByCreatedAtDesc()
          .findAll();
      
      final itineraries = <Itinerary>[];
      
      for (final model in models) {
        try {
          final itinerary = await _modelToDomain(model);
          itineraries.add(itinerary);
        } catch (e) {
          AppLogger.warning('Failed to parse itinerary ${model.itineraryId}: $e');
          // Continue with other itineraries
        }
      }
      
      AppLogger.debug('Loaded ${itineraries.length} itineraries');
      return itineraries;
    } catch (error) {
      AppLogger.error('Failed to load itineraries', error);
      return [];
    }
  }

  @override
  Future<Itinerary?> getItinerary(String id) async {
    try {
      AppLogger.debug('Loading itinerary: $id');
      
      final isar = await _database.database;
      
      final model = await isar.itineraryModels
          .filter()
          .itineraryIdEqualTo(id)
          .findFirst();
      
      if (model == null) {
        AppLogger.debug('Itinerary not found: $id');
        return null;
      }
      
      final itinerary = await _modelToDomain(model);
      AppLogger.debug('Itinerary loaded: ${itinerary.title}');
      return itinerary;
    } catch (error) {
      AppLogger.error('Failed to load itinerary', error);
      return null;
    }
  }

  @override
  Future<Result<void>> deleteItinerary(String id) async {
    return _executeWithErrorHandling(() async {
      AppLogger.info('Deleting itinerary: $id');
      
      final isar = await _database.database;
      
      await isar.writeTxn(() async {
        // Delete itinerary
        final deletedCount = await isar.itineraryModels
            .filter()
            .itineraryIdEqualTo(id)
            .deleteAll();
        
        // Delete associated chat messages
        await isar.chatMessageModels
            .filter()
            .itineraryIdEqualTo(id)
            .deleteAll();
        
        if (deletedCount == 0) {
          throw StorageException('Itinerary not found: $id');
        }
      });
      
      AppLogger.info('Itinerary deleted successfully: $id');
      return const Result.success(null);
    });
  }

  @override
  Future<Result<void>> saveChatHistory(String itineraryId, List<ChatMessage> messages) async {
    return _executeWithErrorHandling(() async {
      AppLogger.debug('Saving chat history for itinerary: $itineraryId (${messages.length} messages)');
      
      final isar = await _database.database;
      
      await isar.writeTxn(() async {
        // Clear existing messages for this itinerary
        await isar.chatMessageModels
            .filter()
            .itineraryIdEqualTo(itineraryId)
            .deleteAll();
        
        // Save new messages
        final models = messages.map((message) => ChatMessageModel.fromDomain(
          message.id,
          itineraryId,
          message.content,
          _messageTypeToModel(message.type),
          message.timestamp,
          message.isStreaming,
          message.tokenCount,
        )).toList();
        
        await isar.chatMessageModels.putAll(models);
      });
      
      AppLogger.debug('Chat history saved successfully for itinerary: $itineraryId');
      return const Result.success(null);
    });
  }

  @override
  Future<List<ChatMessage>> getChatHistory(String itineraryId) async {
    try {
      AppLogger.debug('Loading chat history for itinerary: $itineraryId');
      
      final isar = await _database.database;
      
      final models = await isar.chatMessageModels
          .filter()
          .itineraryIdEqualTo(itineraryId)
          .sortByTimestamp()
          .findAll();
      
      final messages = models.map((model) => ChatMessage(
        id: model.messageId,
        content: model.content,
        type: _messageTypeFromModel(model.type),
        timestamp: model.timestamp,
        isStreaming: model.isStreaming,
        tokenCount: model.tokenCount,
      )).toList();
      
      AppLogger.debug('Loaded ${messages.length} messages for itinerary: $itineraryId');
      return messages;
    } catch (error) {
      AppLogger.error('Failed to load chat history', error);
      return [];
    }
  }

  @override
  Future<Result<void>> clearAllData() async {
    return _executeWithErrorHandling(() async {
      AppLogger.warning('Clearing all local data');
      
      await _database.clearAll();
      
      AppLogger.info('All local data cleared successfully');
      return const Result.success(null);
    });
  }

  @override
  Future<Map<String, dynamic>> getDatabaseStats() async {
    try {
      AppLogger.debug('Getting database statistics');
      
      return await _database.getStats();
    } catch (error) {
      AppLogger.error('Failed to get database stats', error);
      return {};
    }
  }

  /// Execute operation with comprehensive error handling
  Future<Result<T>> _executeWithErrorHandling<T>(
    Future<T> Function() operation,
  ) async {
    try {
      final result = await _circuitBreaker.execute(operation);
      return Result.success(result);
    } catch (error, stackTrace) {
      AppLogger.error('Local storage operation failed', error, stackTrace);
      final failure = ErrorHandler.handleException(error, stackTrace);
      return Result.failure(failure);
    }
  }

  /// Convert Day entity to JSON
  Map<String, dynamic> _dayToJson(Day day) {
    return {
      'date': day.date,
      'summary': day.summary,
      'items': day.items.map((activity) => _activityToJson(activity)).toList(),
    };
  }

  /// Convert Activity entity to JSON
  Map<String, dynamic> _activityToJson(Activity activity) {
    return {
      'time': activity.time,
      'activity': activity.activity,
      'location': activity.location,
      'description': activity.description,
      'mapUrl': activity.mapUrl,
    };
  }

  /// Convert JSON to Day entity
  Day _dayFromJson(Map<String, dynamic> json) {
    return Day(
      date: json['date'] as String,
      summary: json['summary'] as String,
      items: (json['items'] as List<dynamic>)
          .map((item) => _activityFromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Convert JSON to Activity entity
  Activity _activityFromJson(Map<String, dynamic> json) {
    return Activity(
      time: json['time'] as String,
      activity: json['activity'] as String,
      location: json['location'] as String,
      description: json['description'] as String?,
      mapUrl: json['mapUrl'] as String?,
    );
  }

  /// Convert Isar model to domain entity
  Future<Itinerary> _modelToDomain(ItineraryModel model) async {
    try {
      // Parse days JSON
      final daysJsonList = jsonDecode(model.daysJson) as List<dynamic>;
      final days = daysJsonList
          .map((dayJson) => _dayFromJson(dayJson as Map<String, dynamic>))
          .toList();

      return Itinerary(
        id: model.itineraryId,
        title: model.title,
        startDate: model.startDate,
        endDate: model.endDate,
        days: days,
        createdAt: model.createdAt,
        updatedAt: model.updatedAt,
        tokenUsage: model.tokenUsage,
      );
    } catch (e) {
      throw JsonParseException(
        'Failed to parse itinerary model: $e',
        rawJson: model.daysJson,
      );
    }
  }

  /// Convert MessageType to MessageTypeModel
  MessageTypeModel _messageTypeToModel(MessageType type) {
    switch (type) {
      case MessageType.user:
        return MessageTypeModel.user;
      case MessageType.assistant:
        return MessageTypeModel.assistant;
      case MessageType.system:
        return MessageTypeModel.system;
      case MessageType.error:
        return MessageTypeModel.error;
    }
  }

  /// Convert MessageTypeModel to MessageType
  MessageType _messageTypeFromModel(MessageTypeModel type) {
    switch (type) {
      case MessageTypeModel.user:
        return MessageType.user;
      case MessageTypeModel.assistant:
        return MessageType.assistant;
      case MessageTypeModel.system:
        return MessageType.system;
      case MessageTypeModel.error:
        return MessageType.error;
    }
  }

  /// Search itineraries by title or content
  Future<List<Itinerary>> searchItineraries(String query) async {
    try {
      AppLogger.debug('Searching itineraries with query: $query');
      
      final isar = await _database.database;
      
      final models = await isar.itineraryModels
          .filter()
          .titleContains(query, caseSensitive: false)
          .or()
          .daysJsonContains(query, caseSensitive: false)
          .sortByCreatedAtDesc()
          .findAll();
      
      final itineraries = <Itinerary>[];
      
      for (final model in models) {
        try {
          final itinerary = await _modelToDomain(model);
          itineraries.add(itinerary);
        } catch (e) {
          AppLogger.warning('Failed to parse search result ${model.itineraryId}: $e');
        }
      }
      
      AppLogger.debug('Found ${itineraries.length} itineraries matching query');
      return itineraries;
    } catch (error) {
      AppLogger.error('Failed to search itineraries', error);
      return [];
    }
  }

  /// Get itineraries within date range
  Future<List<Itinerary>> getItinerariesInDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      AppLogger.debug('Getting itineraries between $startDate and $endDate');
      
      final isar = await _database.database;
      
      final models = await isar.itineraryModels
          .filter()
          .startDateBetween(startDate, endDate)
          .sortByStartDate()
          .findAll();
      
      final itineraries = <Itinerary>[];
      
      for (final model in models) {
        try {
          final itinerary = await _modelToDomain(model);
          itineraries.add(itinerary);
        } catch (e) {
          AppLogger.warning('Failed to parse itinerary ${model.itineraryId}: $e');
        }
      }
      
      return itineraries;
    } catch (error) {
      AppLogger.error('Failed to get itineraries in date range', error);
      return [];
    }
  }

  /// Backup data to JSON
  Future<Result<String>> exportToJson() async {
    return _executeWithErrorHandling(() async {
      AppLogger.info('Exporting data to JSON');
      
      final itineraries = await getAllItineraries();
      final exportData = {
        'version': '1.0',
        'exportDate': DateTime.now().toIso8601String(),
        'itineraries': itineraries.map((itinerary) => {
          'id': itinerary.id,
          'title': itinerary.title,
          'startDate': itinerary.startDate.toIso8601String(),
          'endDate': itinerary.endDate.toIso8601String(),
          'days': itinerary.days.map((day) => _dayToJson(day)).toList(),
          'createdAt': itinerary.createdAt.toIso8601String(),
          'updatedAt': itinerary.updatedAt.toIso8601String(),
          'tokenUsage': itinerary.tokenUsage,
        }).toList(),
      };
      
      final jsonString = jsonEncode(exportData);
      AppLogger.info('Data exported successfully (${jsonString.length} characters)');
      return jsonString;
    });
  }

  /// Import data from JSON
  Future<Result<int>> importFromJson(String jsonString) async {
    return _executeWithErrorHandling(() async {
      AppLogger.info('Importing data from JSON');
      
      final data = jsonDecode(jsonString) as Map<String, dynamic>;
      final itinerariesData = data['itineraries'] as List<dynamic>;
      
      int importedCount = 0;
      
      for (final itineraryData in itinerariesData) {
        try {
          final itinerary = Itinerary(
            id: itineraryData['id'] as String,
            title: itineraryData['title'] as String,
            startDate: DateTime.parse(itineraryData['startDate'] as String),
            endDate: DateTime.parse(itineraryData['endDate'] as String),
            days: (itineraryData['days'] as List<dynamic>)
                .map((dayData) => _dayFromJson(dayData as Map<String, dynamic>))
                .toList(),
            createdAt: DateTime.parse(itineraryData['createdAt'] as String),
            updatedAt: DateTime.parse(itineraryData['updatedAt'] as String),
            tokenUsage: itineraryData['tokenUsage'] as int,
          );
          
          final result = await saveItinerary(itinerary);
          if (result.isSuccess) {
            importedCount++;
          }
        } catch (e) {
          AppLogger.warning('Failed to import itinerary: $e');
        }
      }
      
      AppLogger.info('Imported $importedCount itineraries successfully');
      return importedCount;
    });
  }

  /// Get circuit breaker statistics
  Map<String, dynamic> getCircuitBreakerStats() {
    return _circuitBreaker.getStats();
  }

  /// Reset circuit breaker
  void resetCircuitBreaker() {
    _circuitBreaker.reset();
    AppLogger.info('Local storage circuit breaker reset');
  }

  /// Dispose resources
  Future<void> dispose() async {
    try {
      await _database.close();
      AppLogger.debug('Local Repository disposed');
    } catch (e) {
      AppLogger.error('Error disposing Local Repository: $e');
    }
  }
}