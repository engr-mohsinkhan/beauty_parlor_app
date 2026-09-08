import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

/// Handles picking and uploading images (service/deal photos) to Firebase Storage.
///
/// Uses raw bytes (Uint8List) instead of dart:io's File, because File-based
/// image APIs don't work correctly on Flutter Web. This version works on
/// Web, Android, and iOS.
class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  /// Opens the gallery so the admin can pick a photo. Returns null if they
  /// cancel. Returns the image as raw bytes. Images are compressed a bit
  /// so uploads stay fast.
  Future<Uint8List?> pickImage({ImageSource source = ImageSource.gallery}) async {
    final picked = await _picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1280,
    );
    if (picked == null) return null;
    return await picked.readAsBytes();
  }

  /// Uploads [bytes] into the given [folder] (e.g. 'services', 'deals')
  /// and returns the public download URL.
  Future<String> uploadImage(Uint8List bytes, String folder) async {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final ref = _storage.ref().child('$folder/$fileName');
    final task = await ref.putData(
      bytes,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return await task.ref.getDownloadURL();
  }

  /// Deletes an image given its full download URL. Safe to call even if
  /// the file doesn't exist / URL is empty - failures are swallowed since
  /// this is just cleanup and shouldn't block the main save/delete flow.
  Future<void> deleteImageByUrl(String url) async {
    if (url.isEmpty) return;
    try {
      await _storage.refFromURL(url).delete();
    } catch (_) {
      // ignore - image may already be gone, or URL wasn't a storage URL
    }
  }
}