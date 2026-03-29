import 'package:flutter/material.dart';

class DailyLog {
  const DailyLog({
    this.id,
    required this.date,
    required this.mood,
    this.sleepHours,
    this.screenTimeHours,
    this.socialLevel,
    this.riskScore,
    this.riskLevel,
    this.notes,
    required this.createdAt,
  });

  final int? id;
  final String date;
  final String mood;
  final double? sleepHours;
  final double? screenTimeHours;
  final int? socialLevel;
  final int? riskScore;
  final String? riskLevel;
  final String? notes;
  final String createdAt;

  DailyLog copyWith({
    int? id,
    String? date,
    String? mood,
    double? sleepHours,
    double? screenTimeHours,
    int? socialLevel,
    int? riskScore,
    String? riskLevel,
    String? notes,
    String? createdAt,
  }) {
    return DailyLog(
      id: id ?? this.id,
      date: date ?? this.date,
      mood: mood ?? this.mood,
      sleepHours: sleepHours ?? this.sleepHours,
      screenTimeHours: screenTimeHours ?? this.screenTimeHours,
      socialLevel: socialLevel ?? this.socialLevel,
      riskScore: riskScore ?? this.riskScore,
      riskLevel: riskLevel ?? this.riskLevel,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'date': date,
      'mood': mood,
      'sleep_hours': sleepHours,
      'screen_time_hours': screenTimeHours,
      'social_level': socialLevel,
      'risk_score': riskScore,
      'risk_level': riskLevel,
      'notes': notes,
      'created_at': createdAt,
    };
  }

  factory DailyLog.fromMap(Map<String, Object?> map) {
    return DailyLog(
      id: map['id'] as int?,
      date: map['date'] as String? ?? '',
      mood: map['mood'] as String? ?? 'neutral',
      sleepHours: (map['sleep_hours'] as num?)?.toDouble(),
      screenTimeHours: (map['screen_time_hours'] as num?)?.toDouble(),
      socialLevel: map['social_level'] as int?,
      riskScore: map['risk_score'] as int?,
      riskLevel: map['risk_level'] as String?,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String? ?? '',
    );
  }

  Color get moodColor {
    switch (mood.toLowerCase()) {
      case 'happy':
        return const Color(0xFF4CAF50);
      case 'neutral':
        return const Color(0xFFFFC107);
      case 'stressed':
        return const Color(0xFFFF9800);
      case 'sad':
        return const Color(0xFFF44336);
      default:
        return Colors.grey;
    }
  }

  String get moodEmoji {
    switch (mood.toLowerCase()) {
      case 'happy':
        return '😊';
      case 'neutral':
        return '😐';
      case 'stressed':
        return '😰';
      case 'sad':
        return '😔';
      default:
        return '🙂';
    }
  }

  Color get riskLevelColor {
    switch ((riskLevel ?? '').toLowerCase()) {
      case 'low':
        return const Color(0xFF4CAF50);
      case 'moderate':
        return const Color(0xFFFF9800);
      case 'high':
        return const Color(0xFFF44336);
      default:
        return Colors.grey;
    }
  }
}
