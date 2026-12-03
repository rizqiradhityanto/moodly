import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum MoodType {
  veryHappy,
  happy,
  neutral,
  anxious,
  stressed;

  String get label {
    switch (this) {
      case MoodType.veryHappy:
        return 'Sangat Senang';
      case MoodType.happy:
        return 'Senang';
      case MoodType.neutral:
        return 'Biasa Saja';
      case MoodType.anxious:
        return 'Lelah / Cemas';
      case MoodType.stressed:
        return 'Sedih / Stres';
    }
  }

  String get shortLabel {
    switch (this) {
      case MoodType.veryHappy:
        return 'Sangat\nSenang';
      case MoodType.happy:
        return 'Senang';
      case MoodType.neutral:
        return 'Biasa\nSaja';
      case MoodType.anxious:
        return 'Lelah /\nCemas';
      case MoodType.stressed:
        return 'Sedih /\nStres';
    }
  }

  String get emoji {
    switch (this) {
      case MoodType.veryHappy:
        return '😄';
      case MoodType.happy:
        return '🙂';
      case MoodType.neutral:
        return '😐';
      case MoodType.anxious:
        return '😟';
      case MoodType.stressed:
        return '😢';
    }
  }

  IconData get icon {
    switch (this) {
      case MoodType.veryHappy:
        return Icons.sentiment_very_satisfied_rounded;
      case MoodType.happy:
        return Icons.sentiment_satisfied_rounded;
      case MoodType.neutral:
        return Icons.sentiment_neutral_rounded;
      case MoodType.anxious:
        return Icons.sentiment_dissatisfied_rounded;
      case MoodType.stressed:
        return Icons.sentiment_very_dissatisfied_rounded;
    }
  }

  /// Skor 1–5 untuk kebutuhan grafik statistik mood mingguan.
  int get score {
    switch (this) {
      case MoodType.veryHappy:
        return 5;
      case MoodType.happy:
        return 4;
      case MoodType.neutral:
        return 3;
      case MoodType.anxious:
        return 2;
      case MoodType.stressed:
        return 1;
    }
  }

  Color get color {
    switch (this) {
      case MoodType.veryHappy:
        return AppColors.moodVeryHappy;
      case MoodType.happy:
        return AppColors.moodHappy;
      case MoodType.neutral:
        return AppColors.moodNeutral;
      case MoodType.anxious:
        return AppColors.moodAnxious;
      case MoodType.stressed:
        return AppColors.moodStressed;
    }
  }

  Color get softColor {
    switch (this) {
      case MoodType.veryHappy:
        return AppColors.moodVeryHappyBg;
      case MoodType.happy:
        return AppColors.moodHappyBg;
      case MoodType.neutral:
        return AppColors.moodNeutralBg;
      case MoodType.anxious:
        return AppColors.moodAnxiousBg;
      case MoodType.stressed:
        return AppColors.moodStressedBg;
    }
  }

  static MoodType fromKey(String key) {
    return MoodType.values.firstWhere(
      (e) => e.name == key,
      orElse: () => MoodType.neutral,
    );
  }
}

/// Model entri mood harian yang siap dimigrasi ke REST API / MySQL.
class MoodEntry {
  final String id;
  final MoodType mood;
  final DateTime createdAt;
  final String? note;

  const MoodEntry({
    required this.id,
    required this.mood,
    required this.createdAt,
    this.note,
  });

  MoodEntry copyWith({
    String? id,
    MoodType? mood,
    DateTime? createdAt,
    String? note,
  }) {
    return MoodEntry(
      id: id ?? this.id,
      mood: mood ?? this.mood,
      createdAt: createdAt ?? this.createdAt,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mood': mood.name,
      'score': mood.score,
      'created_at': createdAt.toIso8601String(),
      'note': note,
    };
  }

  factory MoodEntry.fromJson(Map<String, dynamic> json) {
    return MoodEntry(
      id: json['id'] as String,
      mood: MoodType.fromKey(json['mood'] as String? ?? 'neutral'),
      createdAt: DateTime.parse(json['created_at'] as String),
      note: json['note'] as String?,
    );
  }
}
