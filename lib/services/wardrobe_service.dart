import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/clothing_item.dart';
import 'firestore_service.dart';
import 'storage_service.dart';

/// Centralized state management service for User's Wardrobe with real-time Firebase sync.
class WardrobeService extends ChangeNotifier {
  static final WardrobeService instance = WardrobeService._internal();

  factory WardrobeService() => instance;

  WardrobeService._internal() {
    _loadItems();
    _initFirebaseSync();
  }

  static const String _storageKey = 'mood_closet_wardrobe_items_v1';
  final FirestoreService _firestoreService = FirestoreService();
  final StorageService _storageService = StorageService();

  StreamSubscription<List<ClothingItem>>? _firestoreSubscription;
  StreamSubscription<User?>? _authSubscription;

  List<ClothingItem> _items = [];
  bool _isInitialized = false;

  List<ClothingItem> get items => List.unmodifiable(_items);
  bool get isInitialized => _isInitialized;

  @override
  void dispose() {
    _authSubscription?.cancel();
    _firestoreSubscription?.cancel();
    super.dispose();
  }

  void _initFirebaseSync() {
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      _firestoreSubscription?.cancel();
      if (user != null) {
        _firestoreSubscription =
            _firestoreService.getClothingItemsStream().listen((firestoreItems) {
          _items = firestoreItems.isEmpty ? _items : firestoreItems;
          notifyListeners();
        });
      }
    });
  }

  /// Load items from SharedPreferences or initialize default seed data.
  Future<void> _loadItems() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? jsonString = prefs.getString(_storageKey);

      if (jsonString != null && jsonString.isNotEmpty) {
        final List<dynamic> list = json.decode(jsonString);
        _items = list.map((e) => ClothingItem.fromMap(e)).toList();
      } else {
        _items = _getInitialSeedItems();
        await _saveToStorage();
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Error loading wardrobe: $e');
      _items = _getInitialSeedItems();
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  /// Save current items list to persistent storage.
  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String jsonString =
          json.encode(_items.map((e) => e.toMap()).toList());
      await prefs.setString(_storageKey, jsonString);
    } catch (e) {
      if (kDebugMode) debugPrint('Error saving wardrobe: $e');
    }
  }

  /// Reset to default seed items if user wants to restore.
  Future<void> resetToDefaults() async {
    _items = _getInitialSeedItems();
    await _saveToStorage();
    notifyListeners();
  }

  /// Add new clothing item.
  Future<void> addItem(ClothingItem item) async {
    // If imagePath is a local file, upload to Firebase Storage
    if (!item.imagePath.startsWith('http') &&
        !item.imagePath.startsWith('assets/')) {
      final file = File(item.imagePath);
      if (await file.exists()) {
        final uploadedUrl = await _storageService.uploadClothingImage(file);
        if (uploadedUrl != null) {
          item = item.copyWith(imagePath: uploadedUrl);
        }
      }
    }

    if (FirebaseAuth.instance.currentUser != null) {
      try {
        await _firestoreService.addClothingItem(item);
      } catch (e) {
        if (kDebugMode) debugPrint('Firestore add failed: $e');
      }
    }

    _items.insert(0, item);
    await _saveToStorage();
    notifyListeners();
  }

  /// Update existing clothing item.
  Future<void> updateItem(ClothingItem updatedItem) async {
    final index = _items.indexWhere((e) => e.id == updatedItem.id);
    if (index != -1) {
      _items[index] = updatedItem;
      await _saveToStorage();
      notifyListeners();
    }

    if (FirebaseAuth.instance.currentUser != null) {
      try {
        await _firestoreService.updateClothingItem(updatedItem);
      } catch (e) {
        if (kDebugMode) debugPrint('Firestore update failed: $e');
      }
    }
  }

  /// Delete clothing item by ID.
  Future<void> deleteItem(String id) async {
    _items.removeWhere((e) => e.id == id);
    await _saveToStorage();
    notifyListeners();

    if (FirebaseAuth.instance.currentUser != null) {
      try {
        await _firestoreService.deleteClothingItem(id);
      } catch (e) {
        if (kDebugMode) debugPrint('Firestore delete failed: $e');
      }
    }
  }

  /// Toggle favorite status of clothing item.
  Future<void> toggleFavorite(String id) async {
    final index = _items.indexWhere((e) => e.id == id);
    if (index != -1) {
      final oldItem = _items[index];
      final newFavState = !oldItem.isFavorite;
      _items[index] = oldItem.copyWith(isFavorite: newFavState);
      await _saveToStorage();
      notifyListeners();

      if (FirebaseAuth.instance.currentUser != null) {
        try {
          await _firestoreService.toggleFavorite(id, newFavState);
        } catch (e) {
          if (kDebugMode) debugPrint('Firestore favorite toggle failed: $e');
        }
      }
    }
  }

  /// Count items for a category (handles main categories and specific subcategories).
  int getItemCountForCategory(String categoryName) {
    final target = categoryName.trim().toLowerCase();
    return _items.where((item) {
      final itemCat = item.category.toLowerCase();
      final mainCat = item.mainCategory.toLowerCase();

      if (target == 'tops') return mainCat == 'tops';
      if (target == 'jeans') return mainCat == 'jeans';
      if (target == 'dresses') return mainCat == 'dresses';
      if (target == 'shoes') return mainCat == 'shoes';
      if (target == 'bags' || target == 'bags & accessories') {
        return mainCat == 'bags' || mainCat == 'accessories';
      }
      return mainCat == target || itemCat == target || itemCat.contains(target);
    }).length;
  }

  /// Get filtered & sorted items list for search, category, filter mode, or sorting.
  List<ClothingItem> getFilteredItems({
    String query = '',
    String? categoryFilter,
    String? filterMode, // 'All Items', 'Seasonal', 'Favorites'
    String? occasionFilter,
    String? seasonFilter,
    String? colorFilter,
    String sortBy = 'Newest', // 'Newest', 'Name (A-Z)', 'Brand', 'Favorites First'
  }) {
    final filtered = _items.where((item) {
      // 1. Search Query
      if (query.isNotEmpty) {
        final q = query.toLowerCase();
        final match = item.name.toLowerCase().contains(q) ||
            item.brand.toLowerCase().contains(q) ||
            item.category.toLowerCase().contains(q) ||
            item.color.toLowerCase().contains(q) ||
            item.occasion.toLowerCase().contains(q) ||
            item.season.toLowerCase().contains(q) ||
            item.notes.toLowerCase().contains(q);
        if (!match) return false;
      }

      // 2. Category Filter
      if (categoryFilter != null &&
          categoryFilter.isNotEmpty &&
          categoryFilter != 'All') {
        final cat = categoryFilter.toLowerCase();
        final mainCat = item.mainCategory.toLowerCase();
        final itemCat = item.category.toLowerCase();

        bool catMatch = mainCat == cat ||
            itemCat == cat ||
            itemCat.contains(cat) ||
            (cat == 'bags & accessories' &&
                (mainCat == 'bags' || mainCat == 'accessories'));
        if (!catMatch) return false;
      }

      // 3. Filter Mode
      if (filterMode == 'Favorites') {
        if (!item.isFavorite) return false;
      } else if (filterMode == 'Seasonal') {
        if (item.season == 'All Seasons') return true;
        return item.season == 'Summer' || item.season == 'Spring';
      }

      // 4. Occasion Filter
      if (occasionFilter != null &&
          occasionFilter.isNotEmpty &&
          occasionFilter != 'All Occasions') {
        final occ = occasionFilter.toLowerCase();
        if (!item.occasion.toLowerCase().contains(occ) &&
            item.occasion.toLowerCase() != 'all occasions') {
          return false;
        }
      }

      // 5. Season Filter
      if (seasonFilter != null &&
          seasonFilter.isNotEmpty &&
          seasonFilter != 'All Seasons') {
        final sea = seasonFilter.toLowerCase();
        if (item.season.toLowerCase() != sea &&
            item.season.toLowerCase() != 'all seasons') {
          return false;
        }
      }

      // 6. Color Filter
      if (colorFilter != null &&
          colorFilter.isNotEmpty &&
          colorFilter != 'All Colors') {
        if (item.color.toLowerCase() != colorFilter.toLowerCase()) {
          return false;
        }
      }

      return true;
    }).toList();

    // Sorting logic
    if (sortBy == 'Name (A-Z)') {
      filtered.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    } else if (sortBy == 'Brand') {
      filtered.sort((a, b) => a.brand.toLowerCase().compareTo(b.brand.toLowerCase()));
    } else if (sortBy == 'Favorites First') {
      filtered.sort((a, b) => (b.isFavorite ? 1 : 0).compareTo(a.isFavorite ? 1 : 0));
    }

    return filtered;
  }

  /// AI Outfit Generator logic tailored to specific occasion, mood, and weather.
  /// Strictly sources ONLY existing items from user's inventory.
  /// Returns [] if no matching outfit combination exists in inventory.
  List<ClothingItem> generateOutfit({
    required String occasion,
    required String mood,
    required String weather,
  }) {
    if (_items.isEmpty) return [];

    final reqOccasion = occasion.trim().toLowerCase();
    final reqMood = mood.trim().toLowerCase();
    final reqWeather = weather.trim().toLowerCase();

    // Helper: Score how well a candidate item matches occasion, weather, mood, and color.
    int scoreItem(ClothingItem item) {
      int score = 0;
      final itemOcc = item.occasion.toLowerCase();
      final itemSea = item.season.toLowerCase();
      final itemCat = item.category.toLowerCase();

      // ── Mood Matching ──
      if (reqMood == 'formal' || reqMood == 'confident') {
        if (itemCat.contains('shirt') || itemCat.contains('dress') || itemCat.contains('pant') || itemCat.contains('blazer')) {
          score += 15;
        }
      } else if (reqMood == 'casual' || reqMood == 'happy') {
        if (itemCat.contains('jean') || itemCat.contains('t-shirt') || itemCat.contains('hoodie') || itemCat.contains('sneaker')) {
          score += 15;
        }
      }

      // ── Occasion Matching ──
      if (itemOcc == reqOccasion || itemOcc.contains(reqOccasion)) {
        score += 60;
      } else if (itemOcc == 'all occasions' || itemOcc.isEmpty) {
        score += 25;
      } else if ((reqOccasion == 'university' || reqOccasion == 'casual') &&
          (itemOcc == 'casual' || itemOcc == 'university')) {
        score += 40;
      } else if ((reqOccasion == 'office' || reqOccasion == 'formal') &&
          (itemOcc == 'office' || itemOcc == 'formal')) {
        score += 40;
      } else if ((reqOccasion == 'wedding' || reqOccasion == 'party' || reqOccasion == 'romantic') &&
          (itemOcc == 'wedding' || itemOcc == 'party' || itemOcc == 'romantic')) {
        score += 35;
      } else {
        // Mismatched occasion penalty
        score -= 40;
      }

      // ── Occasion-Specific Category Preferences ──
      if (reqOccasion == 'university') {
        if (itemCat.contains('t-shirt') || itemCat.contains('hoodie') || itemCat.contains('top') || itemCat.contains('shirt')) score += 20;
        if (itemCat.contains('jean') || itemCat.contains('pant')) score += 20;
        if (itemCat.contains('sneaker') || itemCat.contains('shoe')) score += 20;
        if (itemCat.contains('bag') || itemCat.contains('backpack')) score += 20;
      } else if (reqOccasion == 'office') {
        if (itemCat == 'shirts' || itemCat.contains('shirt') || itemCat.contains('blazer')) score += 25;
        if (itemCat.contains('pant') || itemCat.contains('trouser')) score += 25;
        if (itemCat.contains('shoe') || itemCat.contains('oxford') || itemCat.contains('leather')) score += 20;
        if (itemCat.contains('watch') || itemCat.contains('bag')) score += 15;
      } else if (reqOccasion == 'wedding') {
        if (itemCat.contains('dress') || itemCat.contains('suit')) score += 35;
        if (itemCat.contains('heel') || itemCat.contains('shoe')) score += 25;
        if (itemCat.contains('jewelry') || itemCat.contains('clutch') || itemCat.contains('accessory') || itemCat.contains('bag')) score += 20;
      } else if (reqOccasion == 'party') {
        if (itemCat.contains('dress') || itemCat.contains('top')) score += 30;
        if (itemCat.contains('boot') || itemCat.contains('heel') || itemCat.contains('shoe')) score += 25;
        if (itemCat.contains('bag') || itemCat.contains('accessory') || itemCat.contains('jewelry')) score += 20;
      } else if (reqOccasion == 'casual') {
        if (itemCat.contains('t-shirt') || itemCat.contains('hoodie') || itemCat.contains('top')) score += 25;
        if (itemCat.contains('jean') || itemCat.contains('pant')) score += 25;
        if (itemCat.contains('sneaker') || itemCat.contains('shoe')) score += 20;
      } else if (reqOccasion == 'formal') {
        if (itemCat.contains('shirt') || itemCat.contains('dress') || itemCat.contains('jacket')) score += 30;
        if (itemCat.contains('pant') || itemCat.contains('trouser')) score += 25;
        if (itemCat.contains('shoe') || itemCat.contains('heel') || itemCat.contains('watch')) score += 20;
      } else if (reqOccasion == 'romantic') {
        if (itemCat.contains('dress') || itemCat.contains('top')) score += 30;
        if (itemCat.contains('heel') || itemCat.contains('shoe')) score += 25;
        if (itemCat.contains('jewelry') || itemCat.contains('bag') || itemCat.contains('accessory')) score += 20;
      }

      // ── Weather & Season Matching ──
      if (reqWeather.contains('sunny') || reqWeather.contains('hot') || reqWeather.contains('32°c')) {
        if (itemSea == 'summer' || itemSea == 'spring' || itemSea == 'all seasons') score += 20;
        if (itemCat.contains('hoodie') || itemCat.contains('heavy') || itemSea == 'winter') score -= 30;
      } else if (reqWeather.contains('cold') || reqWeather.contains('winter') || reqWeather.contains('12°c')) {
        if (itemSea == 'winter' || itemSea == 'autumn' || itemSea == 'all seasons') score += 20;
        if (itemCat.contains('hoodie') || itemCat.contains('jacket')) score += 15;
      } else if (reqWeather.contains('rainy') || reqWeather.contains('cool')) {
        if (itemCat.contains('jacket') || itemCat.contains('boot') || itemSea == 'all seasons') score += 15;
      }

      // ── Neutral Color Harmony Bonus ──
      final color = item.color.toLowerCase();
      if (color == 'white' || color == 'black' || color == 'grey' || color == 'blue' || color == 'beige') {
        score += 10;
      }

      // ── Favorite Boost ──
      if (item.isFavorite) score += 15;

      return score;
    }

    // Filter items with minimum acceptable match score
    final candidates = List<ClothingItem>.from(_items);
    candidates.sort((a, b) => scoreItem(b).compareTo(scoreItem(a)));

    ClothingItem? bestTop;
    ClothingItem? bestBottom;
    ClothingItem? bestDress;
    ClothingItem? bestShoes;
    ClothingItem? bestAccessory;

    for (final item in candidates) {
      final itemScore = scoreItem(item);
      // Require positive match score to qualify
      if (itemScore < 10) continue;

      final mainCat = item.mainCategory;

      if ((reqOccasion == 'wedding' || reqOccasion == 'party' || reqOccasion == 'romantic') &&
          mainCat == 'Dresses' &&
          bestDress == null &&
          bestTop == null) {
        bestDress = item;
      } else if (mainCat == 'Tops' && bestTop == null && bestDress == null) {
        bestTop = item;
      } else if (mainCat == 'Jeans' && bestBottom == null && bestDress == null) {
        bestBottom = item;
      } else if (mainCat == 'Shoes' && bestShoes == null) {
        bestShoes = item;
      } else if ((mainCat == 'Bags' || mainCat == 'Accessories') && bestAccessory == null) {
        bestAccessory = item;
      }
    }

    List<ClothingItem> outfit = [];

    if (bestDress != null) {
      outfit.add(bestDress);
      if (bestShoes != null) outfit.add(bestShoes);
      if (bestAccessory != null) outfit.add(bestAccessory);
    } else if (bestTop != null && bestBottom != null) {
      outfit.add(bestTop);
      outfit.add(bestBottom);
      if (bestShoes != null) outfit.add(bestShoes);
      if (bestAccessory != null) outfit.add(bestAccessory);
    }

    // Strict Rule: Require a valid complete outfit (at least 2 items matching occasion)
    // If inventory doesn't have matching items for this occasion, return empty list!
    if (outfit.length < 2) {
      return [];
    }

    return outfit;
  }

  /// Default initial seed items supporting all categories and occasions out-of-the-box.
  List<ClothingItem> _getInitialSeedItems() {
    return const [
      // ── University ──
      ClothingItem(
        id: 'u1',
        name: 'Blue Denim Shirt',
        category: 'Shirts',
        color: 'Blue',
        brand: 'Levi\'s',
        size: 'M',
        season: 'All Seasons',
        occasion: 'University',
        isFavorite: true,
        notes: 'Comfortable casual denim shirt',
        imagePath: 'assets/images/tops.png',
      ),
      ClothingItem(
        id: 'u2',
        name: 'Slim Fit Blue Jeans',
        category: 'Jeans',
        color: 'Blue',
        brand: 'Zara',
        size: '32',
        season: 'All Seasons',
        occasion: 'University',
        isFavorite: true,
        notes: 'Classic everyday denim jeans',
        imagePath: 'assets/images/jeans.png',
      ),
      ClothingItem(
        id: 'u3',
        name: 'Classic White Sneakers',
        category: 'Shoes',
        color: 'White',
        brand: 'Nike',
        size: '40',
        season: 'All Seasons',
        occasion: 'University',
        isFavorite: false,
        notes: 'Comfortable college sneakers',
        imagePath: 'assets/images/shoes.png',
      ),
      ClothingItem(
        id: 'u4',
        name: 'Canvas College Backpack',
        category: 'Bags',
        color: 'Grey',
        brand: 'Herschel',
        size: 'Standard',
        season: 'All Seasons',
        occasion: 'University',
        isFavorite: false,
        notes: 'Fits laptop and notebooks',
        imagePath: 'assets/images/bags.png',
      ),

      // ── Office ──
      ClothingItem(
        id: 'o1',
        name: 'Formal White Cotton Shirt',
        category: 'Shirts',
        color: 'White',
        brand: 'Ralph Lauren',
        size: 'L',
        season: 'All Seasons',
        occasion: 'Office',
        isFavorite: true,
        notes: 'Crisp formal white shirt',
        imagePath: 'assets/images/tops.png',
      ),
      ClothingItem(
        id: 'o2',
        name: 'Charcoal Tailored Trousers',
        category: 'Pants',
        color: 'Charcoal Grey',
        brand: 'Mango',
        size: '32',
        season: 'All Seasons',
        occasion: 'Office',
        isFavorite: false,
        notes: 'Tailored trousers for office meetings',
        imagePath: 'assets/images/jeans.png',
      ),
      ClothingItem(
        id: 'o3',
        name: 'Leather Oxford Shoes',
        category: 'Shoes',
        color: 'Black',
        brand: 'Clarks',
        size: '41',
        season: 'All Seasons',
        occasion: 'Office',
        isFavorite: true,
        notes: 'Polished black formal shoes',
        imagePath: 'assets/images/shoes.png',
      ),
      ClothingItem(
        id: 'o4',
        name: 'Classic Leather Watch',
        category: 'Watches',
        color: 'Brown',
        brand: 'Fossil',
        size: 'One Size',
        season: 'All Seasons',
        occasion: 'Office',
        isFavorite: true,
        notes: 'Elegant analog watch',
        imagePath: 'assets/images/bags.png',
      ),

      // ── Wedding ──
      ClothingItem(
        id: 'w1',
        name: 'Emerald Silk Evening Gown',
        category: 'Dresses',
        color: 'Green',
        brand: 'Zara Premium',
        size: 'S',
        season: 'All Seasons',
        occasion: 'Wedding',
        isFavorite: true,
        notes: 'Elegant silk dress for wedding receptions',
        imagePath: 'assets/images/dresses.png',
      ),
      ClothingItem(
        id: 'w2',
        name: 'Gold Stiletto Heels',
        category: 'Shoes',
        color: 'Gold',
        brand: 'Steve Madden',
        size: '38',
        season: 'All Seasons',
        occasion: 'Wedding',
        isFavorite: true,
        notes: 'Glamorous heels for formal events',
        imagePath: 'assets/images/shoes.png',
      ),
      ClothingItem(
        id: 'w3',
        name: 'Designer Evening Clutch',
        category: 'Bags',
        color: 'Gold',
        brand: 'Michael Kors',
        size: 'Mini',
        season: 'All Seasons',
        occasion: 'Wedding',
        isFavorite: true,
        notes: 'Matching gold clutch',
        imagePath: 'assets/images/bags.png',
      ),
      ClothingItem(
        id: 'w4',
        name: 'Diamond Crystal Earrings',
        category: 'Jewelry',
        color: 'Silver',
        brand: 'Swarovski',
        size: 'One Size',
        season: 'All Seasons',
        occasion: 'Wedding',
        isFavorite: true,
        notes: 'Sparkling wedding jewelry',
        imagePath: 'assets/images/bags.png',
      ),

      // ── Party ──
      ClothingItem(
        id: 'p1',
        name: 'Red Satin Cocktail Dress',
        category: 'Dresses',
        color: 'Red',
        brand: 'Mango',
        size: 'M',
        season: 'Summer',
        occasion: 'Party',
        isFavorite: true,
        notes: 'Chic dress for weekend night outs',
        imagePath: 'assets/images/dresses.png',
      ),
      ClothingItem(
        id: 'p2',
        name: 'Black Leather Ankle Boots',
        category: 'Shoes',
        color: 'Black',
        brand: 'Aldo',
        size: '39',
        season: 'All Seasons',
        occasion: 'Party',
        isFavorite: false,
        notes: 'Stylish party boots',
        imagePath: 'assets/images/shoes.png',
      ),
      ClothingItem(
        id: 'p3',
        name: 'Glitter Party Top',
        category: 'T-shirts',
        color: 'Pink',
        brand: 'H&M',
        size: 'M',
        season: 'Summer',
        occasion: 'Party',
        isFavorite: false,
        notes: 'Sparkly evening top',
        imagePath: 'assets/images/today_outfit.png',
      ),

      // ── Casual ──
      ClothingItem(
        id: 'c1',
        name: 'Graphic Cotton T-Shirt',
        category: 'T-shirts',
        color: 'White',
        brand: 'Uniqlo',
        size: 'M',
        season: 'Summer',
        occasion: 'Casual',
        isFavorite: true,
        notes: 'Soft breathable casual t-shirt',
        imagePath: 'assets/images/tops.png',
      ),
      ClothingItem(
        id: 'c2',
        name: 'Cozy Oversized Hoodie',
        category: 'Hoodies',
        color: 'Grey',
        brand: 'Nike',
        size: 'L',
        season: 'Winter',
        occasion: 'Casual',
        isFavorite: true,
        notes: 'Warm casual hoodie',
        imagePath: 'assets/images/today_outfit.png',
      ),
      ClothingItem(
        id: 'c3',
        name: 'Relaxed Cargo Pants',
        category: 'Pants',
        color: 'Beige',
        brand: 'H&M',
        size: '32',
        season: 'All Seasons',
        occasion: 'Casual',
        isFavorite: false,
        notes: 'Comfortable cargo pants',
        imagePath: 'assets/images/jeans.png',
      ),

      // ── Formal ──
      ClothingItem(
        id: 'f1',
        name: 'Navy Blue Tailored Blazer',
        category: 'Jackets',
        color: 'Blue',
        brand: 'Massimo Dutti',
        size: '40R',
        season: 'All Seasons',
        occasion: 'Formal',
        isFavorite: true,
        notes: 'Premium formal suit jacket',
        imagePath: 'assets/images/tops.png',
      ),

      // ── Romantic ──
      ClothingItem(
        id: 'r1',
        name: 'Floral Chiffon Midi Dress',
        category: 'Dresses',
        color: 'Pink',
        brand: 'Forever New',
        size: 'S',
        season: 'Spring',
        occasion: 'Romantic',
        isFavorite: true,
        notes: 'Chic date night dress',
        imagePath: 'assets/images/dresses.png',
      ),
      ClothingItem(
        id: 'r2',
        name: 'Nude Strap Heels',
        category: 'Shoes',
        color: 'Beige',
        brand: 'Steve Madden',
        size: '38',
        season: 'Summer',
        occasion: 'Romantic',
        isFavorite: true,
        notes: 'Elegant date night heels',
        imagePath: 'assets/images/shoes.png',
      ),
    ];
  }
}
