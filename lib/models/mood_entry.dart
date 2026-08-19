import 'dart:convert';

/// Model representing a single daily mood journal entry.
class MoodEntry {
  final String id;
  final DateTime date;
  final int moodScore; // 1=Very Sad, 2=Sad, 3=Neutral, 4=Happy, 5=Very Happy
  final String dominantColor; // Primary color worn that day
  final String notes;
  final String outfitDescription;

  const MoodEntry({
    required this.id,
    required this.date,
    required this.moodScore,
    this.dominantColor = '',
    this.notes = '',
    this.outfitDescription = '',
  });

  /// Emoji representation of mood score.
  String get moodEmoji {
    switch (moodScore) {
      case 1: return '😞';
      case 2: return '😕';
      case 3: return '😐';
      case 4: return '😊';
      case 5: return '😄';
      default: return '😐';
    }
  }

  /// Label for mood score.
  String get moodLabel {
    switch (moodScore) {
      case 1: return 'Very Sad';
      case 2: return 'Sad';
      case 3: return 'Neutral';
      case 4: return 'Happy';
      case 5: return 'Very Happy';
      default: return 'Neutral';
    }
  }

  MoodEntry copyWith({
    String? id,
    DateTime? date,
    int? moodScore,
    String? dominantColor,
    String? notes,
    String? outfitDescription,
  }) {
    return MoodEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      moodScore: moodScore ?? this.moodScore,
      dominantColor: dominantColor ?? this.dominantColor,
      notes: notes ?? this.notes,
      outfitDescription: outfitDescription ?? this.outfitDescription,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'moodScore': moodScore,
      'dominantColor': dominantColor,
      'notes': notes,
      'outfitDescription': outfitDescription,
    };
  }

  factory MoodEntry.fromMap(Map<String, dynamic> map) {
    return MoodEntry(
      id: map['id'] ?? '',
      date: DateTime.parse(map['date'] ?? DateTime.now().toIso8601String()),
      moodScore: map['moodScore'] ?? 3,
      dominantColor: map['dominantColor'] ?? '',
      notes: map['notes'] ?? '',
      outfitDescription: map['outfitDescription'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());
  factory MoodEntry.fromJson(String source) => MoodEntry.fromMap(json.decode(source));
}
