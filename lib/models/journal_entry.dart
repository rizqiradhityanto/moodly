import 'mood_entry.dart';

/// Daftar tag pemicu umum yang dialami mahasiswa.
class JournalTriggers {
  JournalTriggers._();

  static const List<String> all = [
    'Tugas Kuliah',
    'Organisasi',
    'Keuangan',
    'Hubungan',
    'Istirahat',
    'Keluarga',
    'Kesehatan',
  ];
}

/// Model entri jurnal harian yang siap dimigrasi ke REST API / MySQL.
class JournalEntry {
  final String id;
  final String title;
  final String content;
  final MoodType mood;
  final List<String> triggers;
  final DateTime createdAt;
  final DateTime updatedAt;

  const JournalEntry({
    required this.id,
    required this.title,
    required this.content,
    required this.mood,
    required this.triggers,
    required this.createdAt,
    required this.updatedAt,
  });

  JournalEntry copyWith({
    String? id,
    String? title,
    String? content,
    MoodType? mood,
    List<String>? triggers,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return JournalEntry(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      mood: mood ?? this.mood,
      triggers: triggers ?? this.triggers,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'mood': mood.name,
      'triggers': triggers,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory JournalEntry.fromJson(Map<String, dynamic> json) {
    return JournalEntry(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      content: json['content'] as String? ?? '',
      mood: MoodType.fromKey(json['mood'] as String? ?? 'neutral'),
      triggers: (json['triggers'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(
        (json['updated_at'] ?? json['created_at']) as String,
      ),
    );
  }
}
