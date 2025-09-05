import 'package:isar/isar.dart';
import 'package:json_annotation/json_annotation.dart';

part 'itinerary_model.g.dart';

/// Isar collection model for Itinerary
@collection
class ItineraryModel {
  ItineraryModel();
  
  Id id = Isar.autoIncrement;

  @Index()
  late String itineraryId; // UUID for the itinerary

  late String title;
  
  @Index()
  late DateTime startDate;
  
  late DateTime endDate;
  
  /// JSON serialized list of days
  late String daysJson;
  
  @Index()
  late DateTime createdAt;
  
  late DateTime updatedAt;
  
  @Index()
  late int tokenUsage;

  /// Convert from domain model
  factory ItineraryModel.fromDomain(
    String id,
    String title,
    DateTime startDate,
    DateTime endDate,
    String daysJson,
    DateTime createdAt,
    DateTime updatedAt,
    int tokenUsage,
  ) {
    return ItineraryModel()
      ..itineraryId = id
      ..title = title
      ..startDate = startDate
      ..endDate = endDate
      ..daysJson = daysJson
      ..createdAt = createdAt
      ..updatedAt = updatedAt
      ..tokenUsage = tokenUsage;
  }

  /// Convert to domain model
  Map<String, dynamic> toDomain() {
    return {
      'id': itineraryId,
      'title': title,
      'startDate': startDate,
      'endDate': endDate,
      'daysJson': daysJson,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'tokenUsage': tokenUsage,
    };
  }
}

/// JSON serializable Day model
@JsonSerializable()
class DayModel {
  final String date;
  final String summary;
  final List<ActivityModel> items;

  const DayModel({
    required this.date,
    required this.summary,
    required this.items,
  });

  factory DayModel.fromJson(Map<String, dynamic> json) => _$DayModelFromJson(json);
  Map<String, dynamic> toJson() => _$DayModelToJson(this);
}

/// JSON serializable Activity model
@JsonSerializable()
class ActivityModel {
  final String time;
  final String activity;
  final String location;
  final String? description;
  final String? mapUrl;

  const ActivityModel({
    required this.time,
    required this.activity,
    required this.location,
    this.description,
    this.mapUrl,
  });

  factory ActivityModel.fromJson(Map<String, dynamic> json) => _$ActivityModelFromJson(json);
  Map<String, dynamic> toJson() => _$ActivityModelToJson(this);
}