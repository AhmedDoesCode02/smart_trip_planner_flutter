import 'package:equatable/equatable.dart';
import 'day.dart';

/// Core Itinerary entity representing a complete travel plan
class Itinerary extends Equatable {
  const Itinerary({
    required this.id,
    required this.title,
    required this.startDate,
    required this.endDate,
    required this.days,
    required this.createdAt,
    required this.updatedAt,
    required this.tokenUsage,
  });

  final String id;
  final String title;
  final DateTime startDate;
  final DateTime endDate;
  final List<Day> days;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int tokenUsage;

  /// Creates an Itinerary from JSON map
  factory Itinerary.fromJson(Map<String, dynamic> json) {
    return Itinerary(
      id: json['id'] as String? ?? '',
      title: json['title'] as String,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      days: (json['days'] as List<dynamic>)
          .map((dayJson) => Day.fromJson(dayJson as Map<String, dynamic>))
          .toList(),
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
      tokenUsage: json['tokenUsage'] as int? ?? 0,
    );
  }

  /// Converts Itinerary to JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'startDate': startDate.toIso8601String().split('T')[0],
      'endDate': endDate.toIso8601String().split('T')[0],
      'days': days.map((day) => day.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'tokenUsage': tokenUsage,
    };
  }

  /// Creates a copy of this Itinerary with updated fields
  Itinerary copyWith({
    String? id,
    String? title,
    DateTime? startDate,
    DateTime? endDate,
    List<Day>? days,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? tokenUsage,
  }) {
    return Itinerary(
      id: id ?? this.id,
      title: title ?? this.title,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      days: days ?? this.days,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      tokenUsage: tokenUsage ?? this.tokenUsage,
    );
  }

  /// Duration of the trip in days
  int get durationInDays => endDate.difference(startDate).inDays + 1;

  /// Summary text for display
  String get summary {
    if (days.isEmpty) return 'No activities planned';
    final activitiesCount = days.fold<int>(
      0, 
      (sum, day) => sum + day.items.length,
    );
    return '$durationInDays days, $activitiesCount activities';
  }

  @override
  List<Object?> get props => [
        id,
        title,
        startDate,
        endDate,
        days,
        createdAt,
        updatedAt,
        tokenUsage,
      ];
}