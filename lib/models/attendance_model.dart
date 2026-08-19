import 'package:cloud_firestore/cloud_firestore.dart';

class AttendanceModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String eventId;
  final String eventTitle;
  final String status;
  final DateTime? scannedAt;

  AttendanceModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.eventId,
    required this.eventTitle,
    required this.status,
    this.scannedAt,
  });

  factory AttendanceModel.fromMap(Map<String, dynamic> map) {
    return AttendanceModel(
      uid: map["uid"] ?? "",
      name: map["name"] ?? "",
      email: map["email"] ?? "",
      phone: map["phone"] ?? "",
      eventId: map["eventId"] ?? "",
      eventTitle: map["eventTitle"] ?? "",
      status: map["status"] ?? "Present",
      scannedAt: map["scannedAt"] != null
          ? (map["scannedAt"] as Timestamp).toDate()
          : null,
    );
  }
}