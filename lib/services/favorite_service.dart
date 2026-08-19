import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/event_model.dart';

class FavoriteService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ================= TOGGLE FAVORITE =================
  Future<void> toggleFavorite(EventModel event) async {
    final uid = _auth.currentUser!.uid;

    final doc = _firestore
        .collection("users")
        .doc(uid)
        .collection("favorites")
        .doc(event.id);

    final snapshot = await doc.get();

    if (snapshot.exists) {
      await doc.delete();
    } else {
      await doc.set({
        "eventId": event.id,
        "title": event.title,
        "date": event.date,
        "venue": event.venue,
        "imageUrl": event.imageUrl,
        "description": event.description,
        "createdAt": Timestamp.now(),
      });
    }
  }

  // ================= CHECK FAVORITE =================
  Stream<bool> isFavorite(String eventId) {
    final uid = _auth.currentUser!.uid;

    return _firestore
        .collection("users")
        .doc(uid)
        .collection("favorites")
        .doc(eventId)
        .snapshots()
        .map((doc) => doc.exists);
  }

  // ================= GET FAVORITE EVENTS =================
  Stream<List<EventModel>> getFavoriteEvents() {
    final uid = _auth.currentUser!.uid;

    return _firestore
        .collection("users")
        .doc(uid)
        .collection("favorites")
        .orderBy("createdAt", descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();

        return EventModel(
          id: data["eventId"] ?? '',
          title: data["title"] ?? '',
          date: data["date"] ?? '',
          venue: data["venue"] ?? '',
          imageUrl: data["imageUrl"] ?? '',
          description: data["description"] ?? '',
        );
      }).toList();
    });
  }

  // ================= REMOVE FAVORITE =================
  Future<void> removeFavorite(String eventId) async {
    final uid = _auth.currentUser!.uid;

    await _firestore
        .collection("users")
        .doc(uid)
        .collection("favorites")
        .doc(eventId)
        .delete();
  }
}