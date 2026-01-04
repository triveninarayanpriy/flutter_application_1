import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _firebaseStorage = FirebaseStorage.instance;

  /// Upload ID card image to Firebase Storage
  /// Returns the download URL of the uploaded image
  Future<String> uploadIDCard(File image) async {
    try {
      final fileName =
          'verification_ids/${DateTime.now().millisecondsSinceEpoch}_${image.path.split('/').last}';

      final storageRef = _firebaseStorage.ref().child(fileName);

      // Upload file
      await storageRef.putFile(image);

      // Get download URL
      final downloadUrl = await storageRef.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      throw Exception('Failed to upload ID card: $e');
    }
  }

  /// Delete an ID card image from Firebase Storage
  Future<void> deleteIDCard(String imageUrl) async {
    try {
      await _firebaseStorage.refFromURL(imageUrl).delete();
    } catch (e) {
      throw Exception('Failed to delete ID card: $e');
    }
  }
}
