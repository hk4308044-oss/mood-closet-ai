import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/clothing_item.dart';

/// Service for managing Cloud Firestore database operations.
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get current user ID.
  String? get _userId => _auth.currentUser?.uid;

  /// Collection reference for the user's clothing items.
  CollectionReference<Map<String, dynamic>>? get _clothingRef {
    final uid = _userId;
    if (uid == null) return null;
    return _db.collection('users').doc(uid).collection('clothing_items');
  }

  /// Collection reference for the user's calendar outfits.
  CollectionReference<Map<String, dynamic>>? get _calendarRef {
    final uid = _userId;
    if (uid == null) return null;
    return _db.collection('users').doc(uid).collection('calendar_outfits');
  }

  /// Collection reference for the user's mood entries.
  CollectionReference<Map<String, dynamic>>? get _moodRef {
    final uid = _userId;
    if (uid == null) return null;
    return _db.collection('users').doc(uid).collection('mood_entries');
  }

  // ---------------------------------------------------------------------------
  // CLOTHING ITEMS
  // ---------------------------------------------------------------------------

  /// Add a new clothing item to Firestore.
  Future<void> addClothingItem(ClothingItem item) async {
    final ref = _clothingRef;
    if (ref == null) throw Exception('User must be logged in to add items.');

    final docRef = ref.doc();
    final newItem = item.copyWith(id: docRef.id);
    await docRef.set(newItem.toMap());
  }

  /// Get real-time stream of clothing items for the logged-in user.
  Stream<List<ClothingItem>> getClothingItemsStream() {
    final ref = _clothingRef;
    if (ref == null) return Stream.value([]);

    return ref.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => ClothingItem.fromMap(doc.data()))
          .toList();
    });
  }

  /// Get list of clothing items once.
  Future<List<ClothingItem>> getClothingItems() async {
    final ref = _clothingRef;
    if (ref == null) return [];

    final snapshot = await ref.get();
    return snapshot.docs
        .map((doc) => ClothingItem.fromMap(doc.data()))
        .toList();
  }

  /// Update an existing clothing item.
  Future<void> updateClothingItem(ClothingItem item) async {
    final ref = _clothingRef;
    if (ref == null) throw Exception('User must be logged in.');

    await ref.doc(item.id).update(item.toMap());
  }

  /// Toggle favorite status of an item.
  Future<void> toggleFavorite(String itemId, bool isFavorite) async {
    final ref = _clothingRef;
    if (ref == null) return;

    await ref.doc(itemId).update({'isFavorite': isFavorite});
  }

  /// Delete a clothing item from Firestore.
  Future<void> deleteClothingItem(String itemId) async {
    final ref = _clothingRef;
    if (ref == null) return;

    await ref.doc(itemId).delete();
  }

  // ---------------------------------------------------------------------------
  // CALENDAR OUTFITS
  // ---------------------------------------------------------------------------

  /// Stream calendar outfit logs.
  Stream<List<Map<String, dynamic>>> getCalendarOutfitsStream() {
    final ref = _calendarRef;
    if (ref == null) return Stream.value([]);
    return ref.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => doc.data()).toList());
  }

  /// Add or update a calendar outfit log.
  Future<void> saveCalendarOutfit(Map<String, dynamic> data) async {
    final ref = _calendarRef;
    if (ref == null) return;
    final docId = data['id']?.toString() ?? ref.doc().id;
    data['id'] = docId;
    await ref.doc(docId).set(data);
  }

  /// Delete a calendar outfit.
  Future<void> deleteCalendarOutfit(String id) async {
    final ref = _calendarRef;
    if (ref == null) return;
    await ref.doc(id).delete();
  }

  // ---------------------------------------------------------------------------
  // MOOD ENTRIES
  // ---------------------------------------------------------------------------

  /// Stream mood entries.
  Stream<List<Map<String, dynamic>>> getMoodEntriesStream() {
    final ref = _moodRef;
    if (ref == null) return Stream.value([]);
    return ref.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => doc.data()).toList());
  }

  /// Save mood entry.
  Future<void> saveMoodEntry(Map<String, dynamic> data) async {
    final ref = _moodRef;
    if (ref == null) return;
    final docId = data['id']?.toString() ?? ref.doc().id;
    data['id'] = docId;
    await ref.doc(docId).set(data);
  }
}
