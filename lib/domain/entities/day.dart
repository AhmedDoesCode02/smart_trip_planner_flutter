import 'package:equatable/equatable.dart';
import 'activity.dart';

/// Represents a single day in an itinerary
class Day extends Equatable {
  const Day({
    required this.date,
    required this.summary,
    required this.items,
  });

  final String date; // Format: YYYY-MM-DD
  final String summary;
  final List<Activity> items;

  /// Creates a Day from JSON map
  factory Day.fromJson(Map<String, dynamic> json) {
    return Day(
      date: json['date'] as String,
      summary: json['summary'] as String,
      items: (json['items'] as List<dynamic>)
          .map((itemJson) => Activity.fromJson(itemJson as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Converts Day to JSON map
  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'summary': summary,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }

  /// Creates a copy of this Day with updated fields
  Day copyWith({
    String? date,
    String? summary,
    List<Activity>? items,
  }) {
    return Day(
      date: date ?? this.date,
      summary: summary ?? this.summary,
      items: items ?? this.items,
    );
  }

  /// Parsed DateTime from date string
  DateTime get dateTime => DateTime.parse(date);

  /// Formatted date for display (e.g., "April 10, 2025")
  String get formattedDate {
    final dateTime = DateTime.parse(date);
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[dateTime.month - 1]} ${dateTime.day}, ${dateTime.year}';
  }

  /// Total number of activities for this day
  int get activityCount => items.length;

  @override
  List<Object?> get props => [date, summary, items];
}