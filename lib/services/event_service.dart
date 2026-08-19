import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event_model.dart';

class EventService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ================= GET ALL EVENTS =================

  Stream<List<EventModel>> getEvents() {
    return _firestore
        .collection('events')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      print("📦 Total events in Firebase: ${snapshot.docs.length}");
      return snapshot.docs.map((doc) {
        print("📄 Event: ${doc.data()}");
        return EventModel.fromMap(doc.id, doc.data());
      }).toList();
    });
  }

  // ================= SEARCH EVENTS =================

  Stream<List<EventModel>> searchEvents(String query) {
    return _firestore
        .collection('events')
        .snapshots()
        .map((snapshot) {
      final events = snapshot.docs.map((doc) {
        return EventModel.fromMap(doc.id, doc.data());
      }).toList();

      return events.where((event) {
        return event.title
            .toLowerCase()
            .contains(query.toLowerCase());
      }).toList();
    });
  }

  // ==================== ADD THIS METHOD ====================

  //  GET REGISTERED EVENTS (For Profile Screen Statistics)
  Stream<QuerySnapshot> getRegisteredEvents(String uid) {
    return _firestore
        .collection("registrations")
        .doc(uid)
        .collection("my_events")
        .orderBy("registeredAt", descending: true)
        .snapshots();
  }
}