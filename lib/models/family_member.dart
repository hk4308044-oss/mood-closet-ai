import 'dart:convert';

/// Model representing a family member's profile in the Family Closet feature.
class FamilyMember {
  final String id;
  final String name;
  final String avatarEmoji;
  final int avatarColorValue; // Color stored as int for JSON serialization
  final List<String> wardrobeItemIds; // Item IDs belonging to this member

  const FamilyMember({
    required this.id,
    required this.name,
    this.avatarEmoji = '👤',
    this.avatarColorValue = 0xFF7C3AED,
    this.wardrobeItemIds = const [],
  });

  FamilyMember copyWith({
    String? id,
    String? name,
    String? avatarEmoji,
    int? avatarColorValue,
    List<String>? wardrobeItemIds,
  }) {
    return FamilyMember(
      id: id ?? this.id,
      name: name ?? this.name,
      avatarEmoji: avatarEmoji ?? this.avatarEmoji,
      avatarColorValue: avatarColorValue ?? this.avatarColorValue,
      wardrobeItemIds: wardrobeItemIds ?? this.wardrobeItemIds,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'avatarEmoji': avatarEmoji,
      'avatarColorValue': avatarColorValue,
      'wardrobeItemIds': wardrobeItemIds,
    };
  }

  factory FamilyMember.fromMap(Map<String, dynamic> map) {
    return FamilyMember(
      id: map['id'] ?? '',
      name: map['name'] ?? 'Member',
      avatarEmoji: map['avatarEmoji'] ?? '👤',
      avatarColorValue: map['avatarColorValue'] ?? 0xFF7C3AED,
      wardrobeItemIds: List<String>.from(map['wardrobeItemIds'] ?? []),
    );
  }

  String toJson() => json.encode(toMap());
  factory FamilyMember.fromJson(String source) =>
      FamilyMember.fromMap(json.decode(source));
}
