import 'package:equatable/equatable.dart';

/// Represents a single activity within a day's itinerary
class Activity extends Equatable {
  const Activity({
    required this.time,
    required this.activity,
    required this.location,
    this.description,
    this.mapUrl,
  });

  final String time; // Format: HH:MM (24-hour)
  final String activity;
  final String location; // Format: "latitude,longitude"
  final String? description;
  final String? mapUrl;

  /// Creates an Activity from JSON map
  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      time: json['time'] as String,
      activity: json['activity'] as String,
      location: json['location'] as String,
      description: json['description'] as String?,
      mapUrl: json['mapUrl'] as String?,
    );
  }

  /// Converts Activity to JSON map
  Map<String, dynamic> toJson() {
    return {
      'time': time,
      'activity': activity,
      'location': location,
      if (description != null) 'description': description,
      if (mapUrl != null) 'mapUrl': mapUrl,
    };
  }

  /// Creates a copy of this Activity with updated fields
  Activity copyWith({
    String? time,
    String? activity,
    String? location,
    String? description,
    String? mapUrl,
  }) {
    return Activity(
      time: time ?? this.time,
      activity: activity ?? this.activity,
      location: location ?? this.location,
      description: description ?? this.description,
      mapUrl: mapUrl ?? this.mapUrl,
    );
  }

  /// Parses coordinates from location string
  /// Returns [latitude, longitude] or null if invalid format
  List<double>? get coordinates {
    try {
      final parts = location.split(',');
      if (parts.length != 2) return null;
      
      final lat = double.parse(parts[0].trim());
      final lng = double.parse(parts[1].trim());
      
      // Validate coordinate ranges
      if (lat < -90 || lat > 90 || lng < -180 || lng > 180) {
        return null;
      }
      
      return [lat, lng];
    } catch (e) {
      return null;
    }
  }

  /// Latitude from location coordinates
  double? get latitude => coordinates?[0];

  /// Longitude from location coordinates
  double? get longitude => coordinates?[1];

  /// Formatted time for display (e.g., "2:30 PM")
  String get formattedTime {
    try {
      final parts = time.split(':');
      if (parts.length != 2) return time;
      
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      
      if (hour == 0) {
        return '12:${minute.toString().padLeft(2, '0')} AM';
      } else if (hour < 12) {
        return '$hour:${minute.toString().padLeft(2, '0')} AM';
      } else if (hour == 12) {
        return '12:${minute.toString().padLeft(2, '0')} PM';
      } else {
        return '${hour - 12}:${minute.toString().padLeft(2, '0')} PM';
      }
    } catch (e) {
      return time;
    }
  }

  /// Whether this activity has valid coordinates
  bool get hasValidCoordinates => coordinates != null;

  @override
  List<Object?> get props => [time, activity, location, description, mapUrl];
}