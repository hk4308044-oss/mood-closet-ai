import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firestore_service.dart';
import 'wardrobe_service.dart';

/// Model representing a logged outfit entry on a specific date in the Calendar.
class CalendarOutfitEntry {
  final String id;
  final String dateKey; // YYYY-MM-DD
  final String title;
  final String tag;
  final String time;
  final String matchScore;
  final String imagePath;
  final List<String> items;
  final String occasion;
  final String notes;
  final bool isFavorite;

  const CalendarOutfitEntry({
    required this.id,
    required this.dateKey,
    required this.title,
    required this.tag,
    required this.time,
    required this.matchScore,
    required this.imagePath,
    required this.items,
    required this.occasion,
    this.notes = '',
    this.isFavorite = false,
  });

  CalendarOutfitEntry copyWith({
    String? id,
    String? dateKey,
    String? title,
    String? tag,
    String? time,
    String? matchScore,
    String? imagePath,
    List<String>? items,
    String? occasion,
    String? notes,
    bool? isFavorite,
  }) {
    return CalendarOutfitEntry(
      id: id ?? this.id,
      dateKey: dateKey ?? this.dateKey,
      title: title ?? this.title,
      tag: tag ?? this.tag,
      time: time ?? this.time,
      matchScore: matchScore ?? this.matchScore,
      imagePath: imagePath ?? this.imagePath,
      items: items ?? this.items,
      occasion: occasion ?? this.occasion,
      notes: notes ?? this.notes,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'dateKey': dateKey,
      'title': title,
      'tag': tag,
      'time': time,
      'matchScore': matchScore,
      'imagePath': imagePath,
      'items': items,
      'occasion': occasion,
      'notes': notes,
      'isFavorite': isFavorite,
    };
  }

  factory CalendarOutfitEntry.fromMap(Map<String, dynamic> map) {
    return CalendarOutfitEntry(
      id: map['id'] ?? '',
      dateKey: map['dateKey'] ?? '',
      title: map['title'] ?? 'Daily Outfit',
      tag: map['tag'] ?? 'CASUAL CHIC',
      time: map['time'] ?? 'Recorded at 8:45 AM',
      matchScore: map['matchScore'] ?? '98%',
      imagePath: map['imagePath'] ?? 'assets/images/calendar_outfit.png',
      items: List<String>.from(map['items'] ?? []),
      occasion: map['occasion'] ?? 'Casual',
      notes: map['notes'] ?? '',
      isFavorite: map['isFavorite'] ?? false,
    );
  }

  String toJson() => json.encode(toMap());

  factory CalendarOutfitEntry.fromJson(String source) =>
      CalendarOutfitEntry.fromMap(json.decode(source));
}

/// Centralized state management service for Calendar Outfit Logs.
class CalendarService extends ChangeNotifier {
  static final CalendarService instance = CalendarService._internal();

  factory CalendarService() => instance;

  CalendarService._internal() {
    _loadEntries();
    _initFirebaseSync();
  }

  static const String _storageKey = 'mood_closet_calendar_entries_v1';
  final FirestoreService _firestoreService = FirestoreService();

  StreamSubscription<List<Map<String, dynamic>>>? _firestoreSubscription;
  StreamSubscription<User?>? _authSubscription;

  List<CalendarOutfitEntry> _entries = [];
  bool _isInitialized = false;

  List<CalendarOutfitEntry> get entries => List.unmodifiable(_entries);
  bool get isInitialized => _isInitialized;

  static String formatDateKey(DateTime dt) {
    return DateFormat('yyyy-MM-dd').format(dt);
  }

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
            _firestoreService.getCalendarOutfitsStream().listen((rawList) {
          if (rawList.isNotEmpty) {
            _entries = rawList.map((e) => CalendarOutfitEntry.fromMap(e)).toList();
            notifyListeners();
          }
        });
      }
    });
  }

  /// Load saved calendar outfit logs from SharedPreferences.
  Future<void> _loadEntries() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? jsonString = prefs.getString(_storageKey);

      if (jsonString != null && jsonString.isNotEmpty) {
        final List<dynamic> list = json.decode(jsonString);
        _entries = list.map((e) => CalendarOutfitEntry.fromMap(e)).toList();
      } else {
        _entries = _getSeedEntries();
        await _saveToStorage();
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Error loading calendar entries: $e');
      _entries = _getSeedEntries();
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String jsonString =
          json.encode(_entries.map((e) => e.toMap()).toList());
      await prefs.setString(_storageKey, jsonString);
    } catch (e) {
      if (kDebugMode) debugPrint('Error saving calendar entries: $e');
    }
  }

  /// Get outfit entries for a specific date.
  List<CalendarOutfitEntry> getEntriesForDate(DateTime dt) {
    final key = formatDateKey(dt);
    return _entries.where((e) => e.dateKey == key).toList();
  }

  /// Check if a date has recorded outfit entries.
  bool hasEntryForDate(DateTime dt) {
    final key = formatDateKey(dt);
    return _entries.any((e) => e.dateKey == key);
  }

  /// Add new calendar outfit entry.
  Future<void> addEntry(CalendarOutfitEntry entry) async {
    _entries.insert(0, entry);
    await _saveToStorage();
    notifyListeners();

    if (FirebaseAuth.instance.currentUser != null) {
      await _firestoreService.saveCalendarOutfit(entry.toMap());
    }
  }

  /// Update an existing calendar outfit entry.
  Future<void> updateEntry(CalendarOutfitEntry updated) async {
    final index = _entries.indexWhere((e) => e.id == updated.id);
    if (index != -1) {
      _entries[index] = updated;
      await _saveToStorage();
      notifyListeners();

      if (FirebaseAuth.instance.currentUser != null) {
        await _firestoreService.saveCalendarOutfit(updated.toMap());
      }
    }
  }

  /// Delete outfit entry by ID.
  Future<void> deleteEntry(String id) async {
    _entries.removeWhere((e) => e.id == id);
    await _saveToStorage();
    notifyListeners();

    if (FirebaseAuth.instance.currentUser != null) {
      await _firestoreService.deleteCalendarOutfit(id);
    }
  }

  /// Toggle favorite status of calendar outfit entry.
  Future<void> toggleFavorite(String id) async {
    final index = _entries.indexWhere((e) => e.id == id);
    if (index != -1) {
      final old = _entries[index];
      final updated = old.copyWith(isFavorite: !old.isFavorite);
      _entries[index] = updated;
      await _saveToStorage();
      notifyListeners();

      if (FirebaseAuth.instance.currentUser != null) {
        await _firestoreService.saveCalendarOutfit(updated.toMap());
      }
    }
  }

  /// Duplicate an existing outfit entry to another target date.
  Future<void> duplicateEntry(String id, DateTime targetDate) async {
    final index = _entries.indexWhere((e) => e.id == id);
    if (index != -1) {
      final original = _entries[index];
      final copy = original.copyWith(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        dateKey: formatDateKey(targetDate),
        time: 'Copied at ${DateFormat('h:mm a').format(DateTime.now())}',
      );
      _entries.insert(0, copy);
      await _saveToStorage();
      notifyListeners();
    }
  }

  /// Generate an AI outfit using user's wardrobe and log it to the selected date.
  Future<CalendarOutfitEntry?> generateAndSaveAiOutfit(
    DateTime date, {
    String occasion = 'University',
    String mood = 'Casual',
    String weather = 'Sunny, 32°C',
  }) async {
    final recommendedItems = WardrobeService.instance.generateOutfit(
      occasion: occasion,
      mood: mood,
      weather: weather,
    );

    if (recommendedItems.isEmpty) return null;

    final itemNames = recommendedItems.map((e) => e.name).toList();
    final firstItem = recommendedItems.first;

    final entry = CalendarOutfitEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      dateKey: formatDateKey(date),
      title: '$occasion Look',
      tag: occasion.toUpperCase(),
      time: 'Generated at ${DateFormat('h:mm a').format(DateTime.now())}',
      matchScore: '98%',
      imagePath: firstItem.imagePath,
      items: itemNames,
      occasion: occasion,
      notes: 'AI generated outfit for $occasion',
    );

    await addEntry(entry);
    return entry;
  }

  /// Seed initial default calendar entries so user sees recorded outfits right away.
  List<CalendarOutfitEntry> _getSeedEntries() {
    final now = DateTime.now();
    final todayKey = formatDateKey(now);
    final yesterdayKey = formatDateKey(now.subtract(const Duration(days: 1)));
    final threeDaysAgoKey = formatDateKey(now.subtract(const Duration(days: 3)));

    return [
      CalendarOutfitEntry(
        id: 'seed_1',
        dateKey: todayKey,
        title: 'University Outfit',
        tag: 'CASUAL CHIC',
        time: 'Recorded at 8:45 AM',
        matchScore: '98%',
        imagePath: 'assets/images/calendar_outfit.png',
        items: const ['Blue Denim Shirt', 'Slim Fit Blue Jeans', 'Classic White Sneakers', 'Canvas College Backpack'],
        occasion: 'University',
        notes: 'Comfortable outfit for lectures',
        isFavorite: true,
      ),
      CalendarOutfitEntry(
        id: 'seed_2',
        dateKey: yesterdayKey,
        title: 'Executive Meeting',
        tag: 'OFFICE FORMAL',
        time: 'Recorded at 9:00 AM',
        matchScore: '95%',
        imagePath: 'assets/images/today_outfit.png',
        items: const ['Formal White Cotton Shirt', 'Charcoal Tailored Trousers', 'Leather Oxford Shoes', 'Classic Leather Watch'],
        occasion: 'Office',
        notes: 'Polished look for project presentation',
        isFavorite: false,
      ),
      CalendarOutfitEntry(
        id: 'seed_3',
        dateKey: threeDaysAgoKey,
        title: 'Party Night Out',
        tag: 'PARTY NIGHT',
        time: 'Recorded at 7:30 PM',
        matchScore: '97%',
        imagePath: 'assets/images/dresses.png',
        items: const ['Red Satin Cocktail Dress', 'Black Leather Ankle Boots', 'Glitter Party Top'],
        occasion: 'Party',
        notes: 'Weekend dinner party outfit',
        isFavorite: true,
      ),
    ];
  }
}
