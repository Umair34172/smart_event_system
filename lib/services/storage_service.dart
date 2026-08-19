import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String?> uploadProfileImage(File file) async {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      final ref = _storage
          .ref()
          .child("profile_images")
          .child("$uid.jpg");

      final task = await ref.putFile(file);

      final url = await task.ref.getDownloadURL();

      print("✅ IMAGE URL: $url");

      return url;
    } catch (e) {
      print("❌ STORAGE ERROR: $e");
      return null;
    }
  }
}