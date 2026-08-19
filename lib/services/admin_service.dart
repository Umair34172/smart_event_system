import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Check if current user is admin
  Future<bool> isAdmin() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      final doc = await _firestore.collection("users").doc(user.uid).get();
      if (!doc.exists) return false;

      final data = doc.data() as Map<String, dynamic>;
      return data["role"] == "admin";
    } catch (e) {
      return false;
    }
  }

  /// Get current user role
  Future<String> getUserRole() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return "user";

      final doc = await _firestore.collection("users").doc(user.uid).get();
      if (!doc.exists) return "user";

      final data = doc.data() as Map<String, dynamic>;
      return data["role"] ?? "user";
    } catch (e) {
      return "user";
    }
  }
}