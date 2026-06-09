import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  Future<File?> pickImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1080,
      imageQuality: 85,
    );
    if (picked == null) return null;
    return File(picked.path);
  }

  Future<String> uploadTripCoverImage({
    required String userId,
    required String tripId,
    required File imageFile,
  }) async {
    final ref = _storage.ref().child('users/$userId/trip_images/$tripId.jpg');
    final metadata = SettableMetadata(contentType: 'image/jpeg');
    await ref.putFile(imageFile, metadata);
    return ref.getDownloadURL();
  }

  Future<void> deleteTripCoverImage({
    required String userId,
    required String tripId,
  }) async {
    try {
      final ref =
          _storage.ref().child('users/$userId/trip_images/$tripId.jpg');
      await ref.delete();
    } on FirebaseException catch (e) {
      if (e.code != 'object-not-found') rethrow;
    }
  }
}
