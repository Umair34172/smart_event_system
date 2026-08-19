import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<DocumentSnapshot<Map<String, dynamic>>> getUserData() {
    final uid = _auth.currentUser!.uid;

    return _firestore
        .collection("users")
        .doc(uid)
        .snapshots();
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  // ==================== ADD THESE METHODS ====================

  // UPDATE PROFILE IMAGE
  Future<void> updateProfileImage(String url) async {
    final uid = _auth.currentUser!.uid;
    await _firestore.collection("users").doc(uid).update({
      "profileImage": url,
    });
  }

  // UPDATE PROFILE (Full Name + Phone)
  Future<bool> updateProfile({
    required String fullName,
    required String phone,
  }) async {
    try {
      final uid = _auth.currentUser!.uid;
      await _firestore.collection("users").doc(uid).update({
        "fullName": fullName,
        "phone": phone,
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  //  CHANGE PASSWORD
  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final user = _auth.currentUser!;

      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );

      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);

      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case "invalid-credential":
        case "wrong-password":
          return "Current password is incorrect.";

        case "weak-password":
          return "Please choose a stronger password.";

        case "requires-recent-login":
          return "Please login again and then change your password.";

        case "too-many-requests":
          return "Too many attempts. Please try again later.";

        default:
          return "Unable to change password. Please try again.";
      }
    } catch (e) {
      return "Something went wrong. Please try again.";
    }
  }
}