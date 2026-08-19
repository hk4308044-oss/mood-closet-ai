import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/mood_entry.dart';
import 'firestore_service.dart';

/// Service for tracking daily mood and color-happiness correlations.
class MoodJourneyService extends ChangeNotifier {
  static final MoodJourneyService instance = MoodJourneyService._internal();
  factory MoodJourneyService() => instance;
  MoodJourneyService._internal() {
    _load();
    _initFirebaseSync();
  }

  static const String _storageKey = 'mood_journey_entries_v1';
  final FirestoreService _firestoreService = FirestoreService();

  StreamSubscription<List<Map<String, dynamic>>>? _firestoreSubscription;
  StreamSubscription<User?>? _authSubscription;

  List<MoodEntry> _entries = [];

  List<MoodEntry> get entries => List.unmodifiable(_entries);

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
            _firestoreService.getMoodEntriesStream().listen((rawList) {
          if (rawList.isNotEmpty) {
            _entries = rawList.map((e) => MoodEntry.fromMap(e)).toList();
            notifyListeners();
          }
        });
      }
    });
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final list = json.decode(raw) as List<dynamic>;
        _entries = list.map((e) => MoodEntry.fromMap(e)).toList();
      } else {
        _entries = _seedEntries();
        await _save();
      }
    } catch (e) {
      if (kDebugMode) debugPrint('MoodJourneyService load error: $e');
      _entries = _seedEntries();
    }
    notifyListeners();
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, json.encode(_entries.map((e) => e.toMap()).toList()));
    } catch (e) {
      if (kDebugMode) debugPrint('MoodJourneyService save error: $e');
    }
  }

  /// Add or update a mood entry for a given date.
  Future<void> logMood(MoodEntry entry) async {
    final idx = _entries.indexWhere((e) =>
        e.date.year == entry.date.year &&
        e.date.month == entry.date.month &&
        e.date.day == entry.date.day);
    if (idx != -1) {
      _entries[idx] = entry;
    } else {
      _entries.insert(0, entry);
    }
    await _save();
    notifyListeners();

    if (FirebaseAuth.instance.currentUser != null) {
      await _firestoreService.saveMoodEntry(entry.toMap());
    }
  }

  /// Get entry for a specific date (or null if not logged).
  MoodEntry? getEntryForDate(DateTime date) {
    try {
      return _entries.firstWhere((e) =>
          e.date.year == date.year &&
          e.date.month == date.month &&
          e.date.day == date.day);
    } catch (_) {
      return null;
    }
  }

  /// Average mood score for the past N days.
  double get averageMoodLast7Days {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    final recent = _entries.where((e) => e.date.isAfter(cutoff)).toList();
    if (recent.isEmpty) return 3.0;
    return recent.map((e) => e.moodScore).reduce((a, b) => a + b) / recent.length;
  }

  /// Color → average mood score map for recommendations.
  Map<String, double> get colorHappinessMap {
    final Map<String, List<int>> colorScores = {};
    for (final entry in _entries) {
      if (entry.dominantColor.isNotEmpty) {
        colorScores.putIfAbsent(entry.dominantColor, () => []);
        colorScores[entry.dominantColor]!.add(entry.moodScore);
      }
    }
    return colorScores.map((color, scores) {
      final avg = scores.reduce((a, b) => a + b) / scores.length;
      return MapEntry(color, avg);
    });
  }

  /// Returns the top 3 mood-boosting colors based on historical data.
  List<MapEntry<String, double>> get topMoodColors {
    final map = colorHappinessMap;
    final sorted = map.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.take(3).toList();
  }

  /// Entries for a specific month.
  List<MoodEntry> entriesForMonth(int year, int month) {
    return _entries.where((e) => e.date.year == year && e.date.month == month).toList();
  }

  List<MoodEntry> _seedEntries() {
    final now = DateTime.now();
    final colors = ['Blue', 'White', 'Pink', 'Black', 'Green', 'Grey', 'Red', 'Beige'];
    final List<MoodEntry> seeds = [];
    for (int i = 30; i >= 1; i--) {
      final date = now.subtract(Duration(days: i));
      final score = (i % 5) + 1;
      seeds.add(MoodEntry(
        id: 'seed_$i',
        date: date,
        moodScore: score,
        dominantColor: colors[i % colors.length],
        notes: '',
        outfitDescription: 'Casual outfit',
      ));
    }
    return seeds;
  }
}
