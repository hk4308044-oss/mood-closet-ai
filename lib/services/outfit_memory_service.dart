import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/outfit_log.dart';
import '../models/family_member.dart';

/// Service managing outfit wear history, laundry status, and family closet profiles.
class OutfitMemoryService extends ChangeNotifier {
  static final OutfitMemoryService instance = OutfitMemoryService._internal();
  factory OutfitMemoryService() => instance;
  OutfitMemoryService._internal() { _load(); }

  static const String _logsKey = 'outfit_logs_v1';
  static const String _familyKey = 'family_members_v1';
  static const String _activeMemberKey = 'active_family_member_v1';

  List<OutfitLog> _logs = [];
  List<FamilyMember> _familyMembers = [];
  String _activeMemberId = 'me';

  List<OutfitLog> get logs => List.unmodifiable(_logs);
  List<FamilyMember> get familyMembers => List.unmodifiable(_familyMembers);
  String get activeMemberId => _activeMemberId;

  FamilyMember? get activeMember {
    try {
      return _familyMembers.firstWhere((m) => m.id == _activeMemberId);
    } catch (_) {
      return _familyMembers.isNotEmpty ? _familyMembers.first : null;
    }
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Load outfit logs
      final logsRaw = prefs.getString(_logsKey);
      if (logsRaw != null && logsRaw.isNotEmpty) {
        final list = json.decode(logsRaw) as List<dynamic>;
        _logs = list.map((e) => OutfitLog.fromMap(e)).toList();
      } else {
        _logs = _seedLogs();
        await _saveLogs();
      }

      // Load family members
      final familyRaw = prefs.getString(_familyKey);
      if (familyRaw != null && familyRaw.isNotEmpty) {
        final list = json.decode(familyRaw) as List<dynamic>;
        _familyMembers = list.map((e) => FamilyMember.fromMap(e)).toList();
      } else {
        _familyMembers = _seedFamily();
        await _saveFamily();
      }

      _activeMemberId = prefs.getString(_activeMemberKey) ?? 'me';
    } catch (e) {
      if (kDebugMode) print('OutfitMemoryService load error: $e');
      _logs = _seedLogs();
      _familyMembers = _seedFamily();
    }
    notifyListeners();
  }

  Future<void> _saveLogs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_logsKey, json.encode(_logs.map((e) => e.toMap()).toList()));
  }

  Future<void> _saveFamily() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_familyKey, json.encode(_familyMembers.map((e) => e.toMap()).toList()));
  }

  // ── Outfit Log Operations ──

  Future<void> logOutfit(OutfitLog log) async {
    _logs.insert(0, log);
    await _saveLogs();
    notifyListeners();
  }

  Future<void> updateLog(OutfitLog updated) async {
    final idx = _logs.indexWhere((l) => l.id == updated.id);
    if (idx != -1) {
      _logs[idx] = updated;
      await _saveLogs();
      notifyListeners();
    }
  }

  Future<void> toggleWashing(String logId) async {
    final idx = _logs.indexWhere((l) => l.id == logId);
    if (idx != -1) {
      _logs[idx] = _logs[idx].copyWith(needsWashing: !_logs[idx].needsWashing);
      await _saveLogs();
      notifyListeners();
    }
  }

  Future<void> deleteLog(String logId) async {
    _logs.removeWhere((l) => l.id == logId);
    await _saveLogs();
    notifyListeners();
  }

  /// Find previous logs that share clothing items (outfit repeat detection).
  List<OutfitLog> findSimilarLogs(List<String> itemIds) {
    return _logs.where((log) {
      final shared = log.clothingItemIds.where((id) => itemIds.contains(id)).length;
      return shared >= 1;
    }).toList();
  }

  /// Get contextual memory message for a set of item IDs.
  String getOutfitMemoryMessage(List<String> itemIds) {
    final similar = findSimilarLogs(itemIds);
    if (similar.isEmpty) return '';
    final last = similar.first;
    final days = last.daysSinceWorn;
    final hasEvent = last.eventName.isNotEmpty;

    if (hasEvent) {
      return 'You wore a similar outfit at your ${last.eventName}.';
    } else if (last.location.isNotEmpty) {
      return 'You last wore this ${days == 0 ? "today" : "$days days ago"} at ${last.location}.';
    } else if (last.occasion.isNotEmpty) {
      return 'You wore this for ${last.occasion} $days days ago.';
    }
    return 'You last wore this $days days ago.';
  }

  /// Items that need washing (worn 3+ times without reset).
  List<OutfitLog> get dirtyOutfits =>
      _logs.where((l) => l.needsWashing || l.wearCount >= 3).toList();

  List<OutfitLog> get cleanOutfits =>
      _logs.where((l) => !l.needsWashing && l.wearCount < 3).toList();

  /// Time capsule memorable events.
  List<OutfitLog> get memorableEvents =>
      _logs.where((l) => l.isMemorableEvent).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  // ── Family Closet Operations ──

  Future<void> setActiveMember(String memberId) async {
    _activeMemberId = memberId;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activeMemberKey, memberId);
    notifyListeners();
  }

  Future<void> addFamilyMember(FamilyMember member) async {
    _familyMembers.add(member);
    await _saveFamily();
    notifyListeners();
  }

  Future<void> removeFamilyMember(String memberId) async {
    _familyMembers.removeWhere((m) => m.id == memberId);
    if (_activeMemberId == memberId) {
      _activeMemberId = _familyMembers.isNotEmpty ? _familyMembers.first.id : 'me';
    }
    await _saveFamily();
    notifyListeners();
  }

  List<OutfitLog> _seedLogs() {
    final now = DateTime.now();
    return [
      OutfitLog(
        id: 'log1',
        clothingItemIds: ['w1', 'w2', 'w3'],
        date: now.subtract(const Duration(days: 12)),
        location: 'Grand Ballroom',
        occasion: 'Wedding',
        mood: 'Elegant',
        weather: 'Pleasant',
        wearCount: 1,
        eventName: "Cousin's Wedding",
        isMemorableEvent: true,
      ),
      OutfitLog(
        id: 'log2',
        clothingItemIds: ['u1', 'u2', 'u3'],
        date: now.subtract(const Duration(days: 3)),
        location: 'Campus',
        occasion: 'University',
        mood: 'Happy',
        weather: 'Sunny',
        wearCount: 2,
        needsWashing: true,
      ),
      OutfitLog(
        id: 'log3',
        clothingItemIds: ['o1', 'o2', 'o3'],
        date: now.subtract(const Duration(days: 7)),
        location: 'Office Tower',
        occasion: 'Office',
        mood: 'Confident',
        weather: 'Cool',
        wearCount: 1,
        eventName: 'Job Interview',
        isMemorableEvent: true,
      ),
      OutfitLog(
        id: 'log4',
        clothingItemIds: ['p1', 'p2'],
        date: now.subtract(const Duration(days: 20)),
        location: 'City Club',
        occasion: 'Party',
        mood: 'Excited',
        weather: 'Warm',
        wearCount: 1,
        eventName: 'Birthday Celebration',
        isMemorableEvent: true,
      ),
      OutfitLog(
        id: 'log5',
        clothingItemIds: ['c1', 'c3'],
        date: now.subtract(const Duration(days: 1)),
        location: 'Mall',
        occasion: 'Casual',
        mood: 'Relaxed',
        weather: 'Sunny',
        wearCount: 3,
        needsWashing: true,
      ),
    ];
  }

  List<FamilyMember> _seedFamily() {
    return [
      const FamilyMember(
        id: 'me',
        name: 'Hareem (Me)',
        avatarEmoji: '👩',
        avatarColorValue: 0xFF7C3AED,
        wardrobeItemIds: [],
      ),
      const FamilyMember(
        id: 'sister',
        name: 'Zara (Sister)',
        avatarEmoji: '👧',
        avatarColorValue: 0xFFEC4899,
        wardrobeItemIds: ['p1', 'p2', 'r1', 'r2'],
      ),
      const FamilyMember(
        id: 'mom',
        name: 'Ammi (Mom)',
        avatarEmoji: '👩‍🦱',
        avatarColorValue: 0xFF10B981,
        wardrobeItemIds: ['w1', 'w2', 'w3', 'w4'],
      ),
    ];
  }
}
