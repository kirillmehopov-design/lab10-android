import 'package:flutter/foundation.dart';

@immutable
class DiaryEntry {
  const DiaryEntry({
    required this.id,
    required this.photoPath,
    required this.caption,
    required this.timestamp,
    required this.latitude,
    required this.longitude,
    required this.altitude,
    required this.accuracy,
  });

  final String id;
  final String photoPath;
  final String caption;
  final DateTime timestamp;
  final double latitude;
  final double longitude;
  final double altitude;
  final double accuracy;

  Map<String, dynamic> toJson() => {
    'id': id,
    'photoPath': photoPath,
    'caption': caption,
    'timestamp': timestamp.toIso8601String(),
    'latitude': latitude,
    'longitude': longitude,
    'altitude': altitude,
    'accuracy': accuracy,
  };

  factory DiaryEntry.fromJson(Map<String, dynamic> json) => DiaryEntry(
    id: json['id'] as String,
    photoPath: json['photoPath'] as String,
    caption: json['caption'] as String,
    timestamp: DateTime.parse(json['timestamp'] as String),
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    altitude: (json['altitude'] as num).toDouble(),
    accuracy: (json['accuracy'] as num).toDouble(),
  );
}
