import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Service for uploading and managing files in Firebase Storage.
class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Upload an XFile or image file to Firebase Storage cross-platform.
  Future<String?> uploadClothingImage(dynamic imageInput) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception('User must be logged in to upload images.');

    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage.ref().child('users/$uid/clothing_images/$fileName');

      TaskSnapshot uploadTask;
      if (imageInput is XFile) {
        final bytes = await imageInput.readAsBytes();
        uploadTask = await ref.putData(
          bytes,
          SettableMetadata(contentType: 'image/jpeg'),
        );
      } else if (!kIsWeb && imageInput is File) {
        uploadTask = await ref.putFile(imageInput);
      } else if (!kIsWeb && imageInput is String) {
        final file = File(imageInput);
        if (await file.exists()) {
          uploadTask = await ref.putFile(file);
        } else {
          return null;
        }
      } else {
        return null;
      }

      final downloadUrl = await uploadTask.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      debugPrint('Error uploading image to Firebase Storage: $e');
      return null;
    }
  }

  /// Delete an image from Firebase Storage using its URL.
  Future<void> deleteImageByUrl(String imageUrl) async {
    try {
      final ref = _storage.refFromURL(imageUrl);
      await ref.delete();
    } catch (e) {
      debugPrint('Error deleting image: $e');
    }
  }
}
