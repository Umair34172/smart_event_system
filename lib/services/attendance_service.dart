import 'package:cloud_firestore/cloud_firestore.dart';

class AttendanceService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Verify if user is registered for this event
  Future<bool> verifyRegistration({
    required String eventId,
    required String uid,
  }) async {
    try {
      final doc = await _firestore
          .collection("events")
          .doc(eventId)
          .collection("registeredUsers")
          .doc(uid)
          .get();

      return doc.exists;
    } catch (e) {
      return false;
    }
  }

  ///  Check if attendance already marked
  Future<bool> isAttendanceMarked({
    required String eventId,
    required String uid,
  }) async {
    try {
      final doc = await _firestore
          .collection("attendance")
          .doc(eventId)
          .collection("users")
          .doc(uid)
          .get();

      return doc.exists;
    } catch (e) {
      return false;
    }
  }

  /// Get user registration data (name, email, phone)
  Future<Map<String, dynamic>?> getRegistrationData({
    required String eventId,
    required String uid,
  }) async {
    try {
      final doc = await _firestore
          .collection("events")
          .doc(eventId)
          .collection("registeredUsers")
          .doc(uid)
          .get();

      if (!doc.exists) return null;
      return doc.data();
    } catch (e) {
      return null;
    }
  }

  ///  Save attendance with full event data
  Future<bool> markAttendance({
    required String eventId,
    required String eventTitle,
    required String eventDate,
    required String eventVenue,
    required String uid,
    required String name,
    required String email,
    String phone = "",
  }) async {
    try {
      await _firestore
          .collection("attendance")
          .doc(eventId)
          .collection("users")
          .doc(uid)
          .set({
        "uid": uid,
        "eventId": eventId,
        "eventTitle": eventTitle,
        "eventDate": eventDate,
        "eventVenue": eventVenue,
        "name": name,
        "email": email,
        "phone": phone,
        "status": "Present",
        "scannedAt": FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Get attendance of a specific event
  Stream<QuerySnapshot> getAttendanceByEvent(String eventId) {
    return _firestore
        .collection("attendance")
        .doc(eventId)
        .collection("users")
        .orderBy("scannedAt", descending: true)
        .snapshots();
  }

  ///  Get total attendance count for an event
  Future<int> getTotalAttendanceCount(String eventId) async {
    try {
      final snapshot = await _firestore
          .collection("attendance")
          .doc(eventId)
          .collection("users")
          .where("status", isEqualTo: "Present")
          .get();
      return snapshot.docs.length;
    } catch (e) {
      return 0;
    }
  }

  ///  Get registered count for an event
  Stream<int> getRegisteredCount(String eventId) {
    return _firestore
        .collection("events")
        .doc(eventId)
        .collection("registeredUsers")
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  ///  Get present count for an event
  Stream<int> getPresentCount(String eventId) {
    return _firestore
        .collection("attendance")
        .doc(eventId)
        .collection("users")
        .where("status", isEqualTo: "Present")
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }
}