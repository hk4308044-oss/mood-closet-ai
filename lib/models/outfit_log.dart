import 'dart:convert';

/// Model for a logged/worn outfit entry with full context.
class OutfitLog {
  final String id;
  final List<String> clothingItemIds;
  final DateTime date;
  final String location;
  final String occasion;
  final String photoPath;
  final String mood;
  final String weather;
  final int wearCount;
  final bool needsWashing;
  final String eventName; // For time capsule (Birthday, Eid, etc.)
  final bool isMemorableEvent;

  const OutfitLog({
    required this.id,
    required this.clothingItemIds,
    required this.date,
    this.location = '',
    this.occasion = '',
    this.photoPath = '',
    this.mood = '',
    this.weather = '',
    this.wearCount = 1,
    this.needsWashing = false,
    this.eventName = '',
    this.isMemorableEvent = false,
  });

  /// Days since this outfit was last worn.
  int get daysSinceWorn {
    return DateTime.now().difference(date).inDays;
  }

  /// Status label for laundry.
  String get laundryStatus => needsWashing ? 'Needs Washing' : 'Clean';

  OutfitLog copyWith({
    String? id,
    List<String>? clothingItemIds,
    DateTime? date,
    String? location,
    String? occasion,
    String? photoPath,
    String? mood,
    String? weather,
    int? wearCount,
    bool? needsWashing,
    String? eventName,
    bool? isMemorableEvent,
  }) {
    return OutfitLog(
      id: id ?? this.id,
      clothingItemIds: clothingItemIds ?? this.clothingItemIds,
      date: date ?? this.date,
      location: location ?? this.location,
      occasion: occasion ?? this.occasion,
      photoPath: photoPath ?? this.photoPath,
      mood: mood ?? this.mood,
      weather: weather ?? this.weather,
      wearCount: wearCount ?? this.wearCount,
      needsWashing: needsWashing ?? this.needsWashing,
      eventName: eventName ?? this.eventName,
      isMemorableEvent: isMemorableEvent ?? this.isMemorableEvent,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'clothingItemIds': clothingItemIds,
      'date': date.toIso8601String(),
      'location': location,
      'occasion': occasion,
      'photoPath': photoPath,
      'mood': mood,
      'weather': weather,
      'wearCount': wearCount,
      'needsWashing': needsWashing,
      'eventName': eventName,
      'isMemorableEvent': isMemorableEvent,
    };
  }

  factory OutfitLog.fromMap(Map<String, dynamic> map) {
    return OutfitLog(
      id: map['id'] ?? '',
      clothingItemIds: List<String>.from(map['clothingItemIds'] ?? []),
      date: DateTime.parse(map['date'] ?? DateTime.now().toIso8601String()),
      location: map['location'] ?? '',
      occasion: map['occasion'] ?? '',
      photoPath: map['photoPath'] ?? '',
      mood: map['mood'] ?? '',
      weather: map['weather'] ?? '',
      wearCount: map['wearCount'] ?? 1,
      needsWashing: map['needsWashing'] ?? false,
      eventName: map['eventName'] ?? '',
      isMemorableEvent: map['isMemorableEvent'] ?? false,
    );
  }

  String toJson() => json.encode(toMap());
  factory OutfitLog.fromJson(String source) => OutfitLog.fromMap(json.decode(source));
}
