import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/event_model.dart';

class RegistrationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Check if current user is already registered
  Future<bool> isAlreadyRegistered(String eventId) async {
    final user = _auth.currentUser;
    if (user == null) return false;

    final doc = await _firestore
        .collection("users")
        .doc(user.uid)
        .collection("myEvents")
        .doc(eventId)
        .get();

    return doc.exists;
  }

  /// ✅ Check if user can show QR (must be registered)
  Future<bool> canShowQR(String eventId) async {
    final user = _auth.currentUser;
    if (user == null) return false;

    final doc = await _firestore
        .collection("users")
        .doc(user.uid)
        .collection("myEvents")
        .doc(eventId)
        .get();

    return doc.exists;
  }

  /// ✅ NEW: Real-time registration status stream
  Stream<bool> registrationStatus(String eventId) {
    final user = _auth.currentUser;
    if (user == null) return Stream.value(false);

    return _firestore
        .collection("users")
        .doc(user.uid)
        .collection("myEvents")
        .doc(eventId)
        .snapshots()
        .map((doc) => doc.exists);
  }

  /// Register current user for an event
  Future<String> registerEvent(EventModel event) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return "Please login first.";

      final uid = user.uid;
      print("🔍 Registering user: $uid for event: ${event.id}");

      // Get User Data
      final userDoc = await _firestore.collection("users").doc(uid).get();
      if (!userDoc.exists) return "User profile not found.";
      final userData = userDoc.data()!;

      // Already Registered?
      final already = await isAlreadyRegistered(event.id);
      if (already) {
        print("⚠️ User already registered for this event");
        return "You are already registered for this event.";
      }

      // ✅ 1️⃣ SAVE IN USER -> myEvents
      await _firestore
          .collection("users")
          .doc(uid)
          .collection("myEvents")
          .doc(event.id)
          .set({
        "eventId": event.id,
        "title": event.title,
        "date": event.date,
        "venue": event.venue,
        "imageUrl": event.imageUrl,
        "description": event.description,
        "registeredAt": FieldValue.serverTimestamp(),
      });

      // ✅ 2️⃣ SAVE IN REGISTRATIONS (My Registered Events Screen)
      await _firestore
          .collection("registrations")
          .doc(uid)
          .collection("my_events")
          .doc(event.id)
          .set({
        "eventId": event.id,
        "title": event.title,
        "date": event.date,
        "venue": event.venue,
        "imageUrl": event.imageUrl,
        "description": event.description,
        "registeredAt": FieldValue.serverTimestamp(),
      });

      // ✅ 3️⃣ SAVE IN EVENT -> registeredUsers (Admin View + Statistics)
      await _firestore
          .collection("events")
          .doc(event.id)
          .collection("registeredUsers")
          .doc(uid)
          .set({
        "uid": uid,
        "name": userData["fullName"] ?? "",
        "email": userData["email"] ?? "",
        "phone": userData["phone"] ?? "",
        "eventId": event.id,
        "registeredAt": FieldValue.serverTimestamp(),
      });

      // ✅ 4️⃣ INCREASE REGISTERED COUNT
      await _firestore.collection("events").doc(event.id).update({
        "registeredCount": FieldValue.increment(1),
      });

      print("🎉 Registration completed successfully!");
      return "success";
    } catch (e) {
      print("❌ Registration error: $e");
      return e.toString();
    }
  }

  /// Get registered events for current user
  Stream<List<EventModel>> getRegisteredEvents() {
    final uid = _auth.currentUser!.uid;
    return _firestore
        .collection('registrations')
        .doc(uid)
        .collection('my_events')
        .orderBy('registeredAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return EventModel(
          id: data['eventId'] ?? '',
          title: data['title'] ?? '',
          date: data['date'] ?? '',
          venue: data['venue'] ?? '',
          imageUrl: data['imageUrl'] ?? '',
          description: data['description'] ?? '',
        );
      }).toList();
    });
  }

  /// Get current user's registered events (QuerySnapshot - for old code)
  Stream<QuerySnapshot> getMyRegisteredEvents() {
    final uid = _auth.currentUser!.uid;
    return _firestore
        .collection("users")
        .doc(uid)
        .collection("myEvents")
        .orderBy("registeredAt", descending: true)
        .snapshots();
  }

  /// Cancel Registration Method
  Future<void> cancelRegistration(String eventId) async {
    final uid = _auth.currentUser!.uid;
    print("🗑️ Cancelling registration for user: $uid, event: $eventId");

    // Remove from My Registered Events
    await _firestore
        .collection("registrations")
        .doc(uid)
        .collection("my_events")
        .doc(eventId)
        .delete();

    // Remove from User myEvents
    await _firestore
        .collection("users")
        .doc(uid)
        .collection("myEvents")
        .doc(eventId)
        .delete();

    // Remove from Event registeredUsers
    await _firestore
        .collection("events")
        .doc(eventId)
        .collection("registeredUsers")
        .doc(uid)
        .delete();

    // Decrease Registered Count
    await _firestore.collection("events").doc(eventId).update({
      "registeredCount": FieldValue.increment(-1),
    });

    print("✅ Registration cancelled successfully");
  }

  // ✅ NEW: GET USER REGISTRATIONS (For Profile Screen)
  Future<List<Map<String, dynamic>>> getUserRegistrations(String userId) async {
    try {
      final snapshot = await _firestore
          .collection("registrations")
          .doc(userId)
          .collection("my_events")
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'eventId': data['eventId'] ?? '',
          'title': data['title'] ?? '',
          'date': data['date'] ?? '',
          'venue': data['venue'] ?? '',
          'imageUrl': data['imageUrl'] ?? '',
          'description': data['description'] ?? '',
          'registeredAt': data['registeredAt'],
        };
      }).toList();
    } catch (e) {
      print("Error getting user registrations: $e");
      return [];
    }
  }

  // ✅ NEW: GET USER REGISTRATIONS STREAM (For Profile Screen)
  Stream<List<Map<String, dynamic>>> getUserRegistrationsStream(String userId) {
    return _firestore
        .collection("registrations")
        .doc(userId)
        .collection("my_events")
        .orderBy('registeredAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'eventId': data['eventId'] ?? '',
          'title': data['title'] ?? '',
          'date': data['date'] ?? '',
          'venue': data['venue'] ?? '',
          'imageUrl': data['imageUrl'] ?? '',
          'description': data['description'] ?? '',
          'registeredAt': data['registeredAt'],
        };
      }).toList();
    });
  }

  // ✅ NEW: GET REGISTRATION COUNT
  Future<int> getRegistrationCount(String eventId) async {
    try {
      final snapshot = await _firestore
          .collection("events")
          .doc(eventId)
          .collection("registeredUsers")
          .get();

      return snapshot.docs.length;
    } catch (e) {
      print("Error getting registration count: $e");
      return 0;
    }
  }

  // ✅ NEW: CHECK IF USER REGISTERED (With eventId)
  Future<bool> isUserRegistered(String userId, String eventId) async {
    try {
      final snapshot = await _firestore
          .collection("registrations")
          .doc(userId)
          .collection("my_events")
          .doc(eventId)
          .get();

      return snapshot.exists;
    } catch (e) {
      print("Error checking user registration: $e");
      return false;
    }
  }

  // ✅ NEW: GET EVENT REGISTRATIONS (For Admin)
  Future<List<Map<String, dynamic>>> getEventRegistrations(String eventId) async {
    try {
      final snapshot = await _firestore
          .collection("events")
          .doc(eventId)
          .collection("registeredUsers")
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'uid': data['uid'] ?? '',
          'name': data['name'] ?? '',
          'email': data['email'] ?? '',
          'phone': data['phone'] ?? '',
          'registeredAt': data['registeredAt'],
        };
      }).toList();
    } catch (e) {
      print("Error getting event registrations: $e");
      return [];
    }
  }
}