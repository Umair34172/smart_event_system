import 'package:cloud_firestore/cloud_firestore.dart';

class EventStatisticsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<int> totalRegistrations(String eventId) {
    return _firestore
        .collection("events")
        .doc(eventId)
        .collection("registeredUsers")
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }
}