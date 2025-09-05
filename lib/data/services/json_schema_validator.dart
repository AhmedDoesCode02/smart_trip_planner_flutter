import 'dart:convert';
import 'package:logger/logger.dart';
import '../../core/utils/result.dart';
import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/entities.dart';

/// JSON Schema validation result
class ValidationResult {
  const ValidationResult({
    required this.isValid,
    this.errors = const [],
    this.warnings = const [],
  });

  final bool isValid;
  final List<String> errors;
  final List<String> warnings;

  bool get hasErrors => errors.isNotEmpty;
  bool get hasWarnings => warnings.isNotEmpty;

  @override
  String toString() {
    final buffer = StringBuffer('ValidationResult(isValid: $isValid');
    if (hasErrors) {
      buffer.write(', errors: ${errors.length}');
    }
    if (hasWarnings) {
      buffer.write(', warnings: ${warnings.length}');
    }
    buffer.write(')');
    return buffer.toString();
  }
}

/// Service for validating JSON responses against itinerary schema
class JsonSchemaValidator {
  JsonSchemaValidator({Logger? logger}) : _logger = logger ?? Logger();

  final Logger _logger;

  /// The expected JSON schema for itinerary responses
  static const Map<String, dynamic> itinerarySchema = {
    'type': 'object',
    'required': ['title', 'startDate', 'endDate', 'days'],
    'properties': {
      'title': {
        'type': 'string',
        'minLength': 1,
        'maxLength': 200,
        'description': 'Trip title'
      },
      'startDate': {
        'type': 'string',
        'pattern': r'^\d{4}-\d{2}-\d{2}$',
        'description': 'Trip start date (YYYY-MM-DD)'
      },
      'endDate': {
        'type': 'string',
        'pattern': r'^\d{4}-\d{2}-\d{2}$',
        'description': 'Trip end date (YYYY-MM-DD)'
      },
      'days': {
        'type': 'array',
        'minItems': 1,
        'maxItems': 30,
        'items': {
          'type': 'object',
          'required': ['date', 'summary', 'items'],
          'properties': {
            'date': {
              'type': 'string',
              'pattern': r'^\d{4}-\d{2}-\d{2}$',
              'description': 'Day date (YYYY-MM-DD)'
            },
            'summary': {
              'type': 'string',
              'minLength': 1,
              'maxLength': 500,
              'description': 'Day summary'
            },
            'items': {
              'type': 'array',
              'minItems': 1,
              'maxItems': 20,
              'items': {
                'type': 'object',
                'required': ['time', 'activity', 'location'],
                'properties': {
                  'time': {
                    'type': 'string',
                    'pattern': r'^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$',
                    'description': 'Activity time (HH:MM format)'
                  },
                  'activity': {
                    'type': 'string',
                    'minLength': 1,
                    'maxLength': 300,
                    'description': 'Activity description'
                  },
                  'location': {
                    'type': 'string',
                    'pattern': r'^-?([1-8]?[0-9](\.[0-9]+)?|90(\.0+)?),\s*-?(180(\.0+)?|((1[0-7][0-9])|([1-9]?[0-9]))(\.[0-9]+)?)$',
                    'description': 'Coordinates in format latitude,longitude'
                  },
                  'description': {
                    'type': 'string',
                    'maxLength': 1000,
                    'description': 'Optional detailed description'
                  },
                  'mapUrl': {
                    'type': 'string',
                    'format': 'uri',
                    'description': 'Optional map URL'
                  }
                }
              }
            }
          }
        }
      }
    }
  };

  /// Validate JSON string against itinerary schema
  Future<Result<Itinerary>> validateItineraryJson(String jsonString) async {
    try {
      _logger.d('Validating itinerary JSON: ${jsonString.length} characters');

      // First, try to parse as JSON
      final Map<String, dynamic> jsonData;
      try {
        jsonData = jsonDecode(jsonString) as Map<String, dynamic>;
      } catch (e) {
        return Result.failure(
          Failure.jsonParse(message: 'Invalid JSON format: $e'),
        );
      }

      // Validate against schema
      final validationResult = _validateAgainstSchema(jsonData, itinerarySchema);
      
      if (!validationResult.isValid) {
        _logger.w('Schema validation failed: ${validationResult.errors}');
        return Result.failure(
          Failure.validation(
            message: 'Schema validation failed: ${validationResult.errors.join(', ')}',
          ),
        );
      }

      // Log warnings if any
      if (validationResult.hasWarnings) {
        _logger.w('Schema validation warnings: ${validationResult.warnings}');
      }

      // Convert to domain entity
      final itinerary = await _convertToItinerary(jsonData);
      
      _logger.i('Successfully validated and converted itinerary: ${itinerary.title}');
      return Result.success(itinerary);

    } catch (e, stackTrace) {
      _logger.e('Validation error', error: e, stackTrace: stackTrace);
      return Result.failure(
        Failure.unknown(message: 'Validation failed: $e'),
      );
    }
  }

  /// Validate a partial JSON response (for streaming)
  ValidationResult validatePartialJson(String partialJson) {
    try {
      // Try to parse as complete JSON first
      try {
        final jsonData = jsonDecode(partialJson) as Map<String, dynamic>;
        return _validateAgainstSchema(jsonData, itinerarySchema);
      } catch (e) {
        // If parsing fails, check if it's a valid partial JSON
        return _validatePartialStructure(partialJson);
      }
    } catch (e) {
      return ValidationResult(
        isValid: false,
        errors: ['Partial validation failed: $e'],
      );
    }
  }

  /// Extract and validate JSON from mixed content (e.g., markdown with JSON blocks)
  Future<Result<Itinerary>> extractAndValidateJson(String content) async {
    try {
      _logger.d('Extracting JSON from content: ${content.length} characters');

      // Look for JSON blocks in markdown
      final jsonBlocks = _extractJsonBlocks(content);
      
      if (jsonBlocks.isEmpty) {
        // Try to find JSON without markdown blocks
        final cleanJson = _extractRawJson(content);
        if (cleanJson != null) {
          return validateItineraryJson(cleanJson);
        }
        
        return Result.failure(
          Failure.jsonParse(message: 'No valid JSON found in content'),
        );
      }

      // Try each JSON block until one validates
      for (final jsonBlock in jsonBlocks) {
        final result = await validateItineraryJson(jsonBlock);
        if (result.isSuccess) {
          return result;
        }
      }

      return Result.failure(
        Failure.validation(message: 'No valid itinerary JSON found in ${jsonBlocks.length} blocks'),
      );

    } catch (e, stackTrace) {
      _logger.e('JSON extraction failed', error: e, stackTrace: stackTrace);
      return Result.failure(
        Failure.unknown(message: 'JSON extraction failed: $e'),
      );
    }
  }

  /// Validate JSON data against schema
  ValidationResult _validateAgainstSchema(
    Map<String, dynamic> data,
    Map<String, dynamic> schema,
  ) {
    final errors = <String>[];
    final warnings = <String>[];

    try {
      _validateObject(data, schema, '', errors, warnings);
    } catch (e) {
      errors.add('Validation error: $e');
    }

    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      warnings: warnings,
    );
  }

  /// Validate object against schema recursively
  void _validateObject(
    dynamic data,
    Map<String, dynamic> schema,
    String path,
    List<String> errors,
    List<String> warnings,
  ) {
    final type = schema['type'] as String?;
    
    if (type == 'object') {
      if (data is! Map<String, dynamic>) {
        errors.add('$path: Expected object, got ${data.runtimeType}');
        return;
      }

      // Check required fields
      final required = schema['required'] as List<dynamic>? ?? [];
      for (final field in required) {
        if (!data.containsKey(field)) {
          errors.add('$path: Missing required field "$field"');
        }
      }

      // Validate properties
      final properties = schema['properties'] as Map<String, dynamic>? ?? {};
      for (final entry in properties.entries) {
        final fieldName = entry.key;
        final fieldSchema = entry.value as Map<String, dynamic>;
        
        if (data.containsKey(fieldName)) {
          final fieldPath = path.isEmpty ? fieldName : '$path.$fieldName';
          _validateObject(data[fieldName], fieldSchema, fieldPath, errors, warnings);
        }
      }
    } else if (type == 'array') {
      if (data is! List) {
        errors.add('$path: Expected array, got ${data.runtimeType}');
        return;
      }

      final minItems = schema['minItems'] as int?;
      final maxItems = schema['maxItems'] as int?;
      
      if (minItems != null && data.length < minItems) {
        errors.add('$path: Array too short (${data.length} < $minItems)');
      }
      
      if (maxItems != null && data.length > maxItems) {
        errors.add('$path: Array too long (${data.length} > $maxItems)');
      }

      // Validate array items
      final itemSchema = schema['items'] as Map<String, dynamic>?;
      if (itemSchema != null) {
        for (int i = 0; i < data.length; i++) {
          _validateObject(data[i], itemSchema, '$path[$i]', errors, warnings);
        }
      }
    } else if (type == 'string') {
      if (data is! String) {
        errors.add('$path: Expected string, got ${data.runtimeType}');
        return;
      }

      final minLength = schema['minLength'] as int?;
      final maxLength = schema['maxLength'] as int?;
      final pattern = schema['pattern'] as String?;

      if (minLength != null && data.length < minLength) {
        errors.add('$path: String too short (${data.length} < $minLength)');
      }
      
      if (maxLength != null && data.length > maxLength) {
        warnings.add('$path: String very long (${data.length} > $maxLength)');
      }

      if (pattern != null) {
        final regex = RegExp(pattern);
        if (!regex.hasMatch(data)) {
          errors.add('$path: String does not match pattern "$pattern"');
        }
      }
    }
  }

  /// Validate partial JSON structure
  ValidationResult _validatePartialStructure(String partialJson) {
    final warnings = <String>[];
    
    // Basic checks for partial JSON
    if (partialJson.trim().isEmpty) {
      return const ValidationResult(isValid: true);
    }

    // Check if it starts with expected structure
    if (!partialJson.trim().startsWith('{')) {
      return const ValidationResult(
        isValid: false,
        errors: ['JSON must start with opening brace'],
      );
    }

    // Count braces to see if structure is reasonable
    final openBraces = '{'.allMatches(partialJson).length;
    final closeBraces = '}'.allMatches(partialJson).length;
    
    if (closeBraces > openBraces) {
      return const ValidationResult(
        isValid: false,
        errors: ['Too many closing braces'],
      );
    }

    if (openBraces - closeBraces > 10) {
      warnings.add('Many unclosed braces (${openBraces - closeBraces})');
    }

    return ValidationResult(
      isValid: true,
      warnings: warnings,
    );
  }

  /// Extract JSON blocks from markdown content
  List<String> _extractJsonBlocks(String content) {
    final jsonBlocks = <String>[];
    final regex = RegExp(r'```(?:json)?\s*\n(.*?)\n```', dotAll: true);
    
    for (final match in regex.allMatches(content)) {
      final jsonContent = match.group(1)?.trim();
      if (jsonContent != null && jsonContent.isNotEmpty) {
        jsonBlocks.add(jsonContent);
      }
    }

    return jsonBlocks;
  }

  /// Extract raw JSON from content
  String? _extractRawJson(String content) {
    // Look for JSON-like structure
    final startIndex = content.indexOf('{');
    if (startIndex == -1) return null;

    final endIndex = content.lastIndexOf('}');
    if (endIndex == -1 || endIndex <= startIndex) return null;

    return content.substring(startIndex, endIndex + 1);
  }

  /// Convert validated JSON to Itinerary entity
  Future<Itinerary> _convertToItinerary(Map<String, dynamic> jsonData) async {
    try {
      // Parse dates
      final startDate = DateTime.parse(jsonData['startDate']);
      final endDate = DateTime.parse(jsonData['endDate']);

      // Convert days
      final daysData = jsonData['days'] as List<dynamic>;
      final days = <Day>[];

      for (final dayData in daysData) {
        final dayMap = dayData as Map<String, dynamic>;
        final itemsData = dayMap['items'] as List<dynamic>;
        final activities = <Activity>[];

        for (final itemData in itemsData) {
          final itemMap = itemData as Map<String, dynamic>;
          activities.add(Activity(
            time: itemMap['time'],
            activity: itemMap['activity'],
            location: itemMap['location'],
            description: itemMap['description'],
            mapUrl: itemMap['mapUrl'],
          ));
        }

        days.add(Day(
          date: dayMap['date'],
          summary: dayMap['summary'],
          items: activities,
        ));
      }

      return Itinerary(
        id: '', // Will be set when saved
        title: jsonData['title'],
        startDate: startDate,
        endDate: endDate,
        days: days,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        tokenUsage: 0, // Will be updated separately
      );

    } catch (e) {
      throw JsonValidationException('Failed to convert JSON to Itinerary: $e');
    }
  }

  /// Get schema version for evolution support
  String get schemaVersion => '1.0.0';

  /// Check if schema supports evolution from older version
  bool supportsSchemaEvolution(String fromVersion) {
    // For now, only support current version
    return fromVersion == schemaVersion;
  }

  /// Migrate schema from older version (for future use)
  Map<String, dynamic> migrateSchema(
    Map<String, dynamic> oldData,
    String fromVersion,
  ) {
    if (fromVersion == schemaVersion) {
      return oldData;
    }

    // Future migration logic would go here
    throw JsonValidationException(
      'Schema migration from $fromVersion to $schemaVersion not supported',
    );
  }
}