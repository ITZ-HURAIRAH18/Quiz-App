import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  final FirebaseStorage _storage;
  final Uuid _uuid;

  StorageService({
    FirebaseStorage? storage,
    Uuid? uuid,
  })  : _storage = storage ?? FirebaseStorage.instance,
        _uuid = uuid ?? const Uuid();

  Future<String> uploadProfileImage(String userId, File image) async {
    try {
      final ext = image.path.split('.').last;
      final filename = 'profile_${_uuid.v4()}.$ext';
      final ref = _storage.ref().child('users/$userId/profile/$filename');

      final metadata = SettableMetadata(
        contentType: 'image/${ext == 'jpg' ? 'jpeg' : ext}',
        customMetadata: {'userId': userId},
      );

      await ref.putFile(image, metadata);
      return await ref.getDownloadURL();
    } on FirebaseException catch (e) {
      throw StorageServiceException('Failed to upload image: ${e.message}');
    }
  }

  Future<void> deleteFile(String url) async {
    try {
      final ref = _storage.refFromURL(url);
      await ref.delete();
    } on FirebaseException catch (e) {
      throw StorageServiceException('Failed to delete file: ${e.message}');
    }
  }

  Future<String> getDownloadUrl(String path) async {
    try {
      final ref = _storage.ref().child(path);
      return await ref.getDownloadURL();
    } on FirebaseException catch (e) {
      throw StorageServiceException('Failed to get download URL: ${e.message}');
    }
  }
}

class StorageServiceException implements Exception {
  final String message;
  const StorageServiceException(this.message);

  @override
  String toString() => message;
}
