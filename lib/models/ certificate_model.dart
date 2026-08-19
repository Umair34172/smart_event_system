import 'package:cloud_firestore/cloud_firestore.dart';

class CertificateModel {
  final String id;
  final String certificateNo;

  final String uid;
  final String userName;
  final String email;

  final String eventId;
  final String eventTitle;

  final String attendanceStatus;

  final String generatedBy;

  final String status;

  final String? pdfUrl;

  final DateTime issueDate;

  // NEW FIELDS
  final bool isDeleted;
  final bool isVerified;
  final int version;
  final int downloadCount;

  const CertificateModel({
    required this.id,
    required this.certificateNo,

    required this.uid,
    required this.userName,
    required this.email,

    required this.eventId,
    required this.eventTitle,

    required this.attendanceStatus,

    required this.generatedBy,

    required this.status,

    required this.issueDate,

    this.pdfUrl,

    // New fields with defaults
    this.isDeleted = false,
    this.isVerified = false,
    this.version = 1,
    this.downloadCount = 0,
  });

  factory CertificateModel.fromMap(
      Map<String, dynamic> map,
      String documentId,
      ) {
    return CertificateModel(
      id: documentId,

      certificateNo: map["certificateNo"] ?? "",

      uid: map["uid"] ?? "",
      userName: map["userName"] ?? "",
      email: map["email"] ?? "",

      eventId: map["eventId"] ?? "",
      eventTitle: map["eventTitle"] ?? "",

      attendanceStatus: map["attendanceStatus"] ?? "Absent",

      generatedBy: map["generatedBy"] ?? "",

      status: map["status"] ?? "Generated",

      pdfUrl: map["pdfUrl"],

      issueDate: (map["issueDate"] as Timestamp).toDate(),

      // New fields from Firestore
      isDeleted: map["isDeleted"] ?? false,
      isVerified: map["isVerified"] ?? false,
      version: map["version"] ?? 1,
      downloadCount: map["downloadCount"] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "certificateNo": certificateNo,

      "uid": uid,
      "userName": userName,
      "email": email,

      "eventId": eventId,
      "eventTitle": eventTitle,

      "attendanceStatus": attendanceStatus,

      "generatedBy": generatedBy,

      "status": status,

      "pdfUrl": pdfUrl,

      "issueDate": Timestamp.fromDate(issueDate),

      // New fields to Firestore
      "isDeleted": isDeleted,
      "isVerified": isVerified,
      "version": version,
      "downloadCount": downloadCount,
    };
  }

  CertificateModel copyWith({
    String? id,
    String? certificateNo,

    String? uid,
    String? userName,
    String? email,

    String? eventId,
    String? eventTitle,

    String? attendanceStatus,

    String? generatedBy,

    String? status,

    String? pdfUrl,

    DateTime? issueDate,

    //  New fields in copyWith
    bool? isDeleted,
    bool? isVerified,
    int? version,
    int? downloadCount,
  }) {
    return CertificateModel(
      id: id ?? this.id,

      certificateNo: certificateNo ?? this.certificateNo,

      uid: uid ?? this.uid,
      userName: userName ?? this.userName,
      email: email ?? this.email,

      eventId: eventId ?? this.eventId,
      eventTitle: eventTitle ?? this.eventTitle,

      attendanceStatus: attendanceStatus ?? this.attendanceStatus,

      generatedBy: generatedBy ?? this.generatedBy,

      status: status ?? this.status,

      pdfUrl: pdfUrl ?? this.pdfUrl,

      issueDate: issueDate ?? this.issueDate,


      isDeleted: isDeleted ?? this.isDeleted,
      isVerified: isVerified ?? this.isVerified,
      version: version ?? this.version,
      downloadCount: downloadCount ?? this.downloadCount,
    );
  }
}