import 'dart:convert';

/// Complete model for user's clothing items in Wardrobe.
class ClothingItem {
  final String id;
  final String name;
  final String category; // Tops, Shirts, T-shirts, Hoodies, Jackets, Jeans, Pants, Dresses, Shoes, Bags, Accessories, Watches, Jewelry
  final String color;
  final String brand;
  final String size;
  final String season; // Summer, Winter, Spring, Autumn, All Seasons
  final String occasion; // University, Office, Wedding, Party, Casual, Formal, All Occasions
  final bool isFavorite;
  final String notes;
  final String imagePath; // Asset path or file path

  const ClothingItem({
    required this.id,
    required this.name,
    required this.category,
    required this.color,
    required this.brand,
    required this.size,
    required this.season,
    required this.occasion,
    this.isFavorite = false,
    this.notes = '',
    required this.imagePath,
  });

  /// Map detailed category to top-level main category section.
  String get mainCategory {
    final cat = category.trim().toLowerCase();
    if (cat.contains('top') || cat.contains('shirt') || cat.contains('hoodie') || cat.contains('jacket')) {
      return 'Tops';
    } else if (cat.contains('jean') || cat.contains('pant') || cat.contains('trouser')) {
      return 'Jeans';
    } else if (cat.contains('dress')) {
      return 'Dresses';
    } else if (cat.contains('shoe') || cat.contains('sneaker') || cat.contains('boot') || cat.contains('heel')) {
      return 'Shoes';
    } else if (cat.contains('bag') || cat.contains('purse')) {
      return 'Bags';
    } else {
      return 'Accessories';
    }
  }

  ClothingItem copyWith({
    String? id,
    String? name,
    String? category,
    String? color,
    String? brand,
    String? size,
    String? season,
    String? occasion,
    bool? isFavorite,
    String? notes,
    String? imagePath,
  }) {
    return ClothingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      color: color ?? this.color,
      brand: brand ?? this.brand,
      size: size ?? this.size,
      season: season ?? this.season,
      occasion: occasion ?? this.occasion,
      isFavorite: isFavorite ?? this.isFavorite,
      notes: notes ?? this.notes,
      imagePath: imagePath ?? this.imagePath,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'color': color,
      'brand': brand,
      'size': size,
      'season': season,
      'occasion': occasion,
      'isFavorite': isFavorite,
      'notes': notes,
      'imagePath': imagePath,
    };
  }

  factory ClothingItem.fromMap(Map<String, dynamic> map) {
    return ClothingItem(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      category: map['category'] ?? 'Tops',
      color: map['color'] ?? 'White',
      brand: map['brand'] ?? 'Generic',
      size: map['size'] ?? 'M',
      season: map['season'] ?? 'All Seasons',
      occasion: map['occasion'] ?? 'All Occasions',
      isFavorite: map['isFavorite'] ?? false,
      notes: map['notes'] ?? '',
      imagePath: map['imagePath'] ?? 'assets/images/tops.png',
    );
  }

  String toJson() => json.encode(toMap());

  factory ClothingItem.fromJson(String source) =>
      ClothingItem.fromMap(json.decode(source));
}
