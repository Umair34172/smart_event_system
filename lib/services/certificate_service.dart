import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/ certificate_model.dart';

class CertificateService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = "certificates";

  // ==================== LOG CERTIFICATE ACTIVITY ====================

  Future<void> logCertificateActivity({
    required String certificateId,
    required String action,
    required String performedBy,
  }) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(certificateId)
          .collection("logs")
          .add({
        "action": action,
        "performedBy": performedBy,
        "timestamp": FieldValue.serverTimestamp(),
      });
    } catch (e) {
      // ignore
    }
  }

  // ==================== PART 1: GENERATE CERTIFICATE ====================

  Future<bool> generateCertificate({
    required CertificateModel certificate,
  }) async {
    try {
      final docRef = await _firestore.collection(_collection).add({
        ...certificate.toMap(),

        // Delete Info
        "isDeleted": false,
        "deletedAt": null,
        "deletedBy": null,

        // Download Info
        "downloadCount": 0,
        "lastDownloadedAt": null,
        "lastDownloadedBy": null,

        // Verification Info
        "isVerified": false,
        "verifiedAt": null,
        "verifiedBy": null,

        // Regeneration Info
        "version": 1,
        "regeneratedAt": null,
        "regeneratedBy": null,

        // Audit
        "createdAt": FieldValue.serverTimestamp(),
        "updatedAt": FieldValue.serverTimestamp(),
      });

      await logCertificateActivity(
        certificateId: docRef.id,
        action: "Certificate Generated",
        performedBy: "Admin",
      );

      return true;
    } catch (e) {
      return false;
    }
  }

  // ==================== PART 2: CHECK IF CERTIFICATE EXISTS ====================

  Future<bool> certificateExists({
    required String uid,
    required String eventId,
  }) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where("uid", isEqualTo: uid)
          .where("eventId", isEqualTo: eventId)
          .where("isDeleted", isEqualTo: false)
          .limit(1)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // ==================== PART 3: GET USER CERTIFICATES ====================

  Stream<QuerySnapshot> getUserCertificates(String uid) {
    return _firestore
        .collection(_collection)
        .where("isDeleted", isEqualTo: false)
        .where("uid", isEqualTo: uid)
        .orderBy("issueDate", descending: true)
        .snapshots();
  }

  // ==================== PART 4: GET CERTIFICATES BY EVENT ====================

  Stream<QuerySnapshot> getCertificatesByEvent(String eventId) {
    return _firestore
        .collection(_collection)
        .where("eventId", isEqualTo: eventId)
        .where("isDeleted", isEqualTo: false)
        .orderBy("issueDate", descending: true)
        .snapshots();
  }

  // ==================== PART 5: VERIFY CERTIFICATE ====================

  Future<CertificateModel?> verifyCertificate(String certificateNo) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where("certificateNo", isEqualTo: certificateNo)
          .where("isDeleted", isEqualTo: false)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        return null;
      }

      return CertificateModel.fromMap(
        snapshot.docs.first.data(),
        snapshot.docs.first.id,
      );
    } catch (e) {
      return null;
    }
  }

  // ==================== PART 6: DELETE CERTIFICATE ====================

  Future<bool> deleteCertificate(String documentId) async {
    try {
      await _firestore.collection(_collection).doc(documentId).delete();
      return true;
    } catch (e) {
      return false;
    }
  }

  // ✅ Bulk Delete Certificates
  Future<bool> deleteCertificates(List<String> documentIds) async {
    try {
      final batch = _firestore.batch();
      for (final id in documentIds) {
        final docRef = _firestore.collection(_collection).doc(id);
        batch.delete(docRef);
      }
      await batch.commit();
      return true;
    } catch (e) {
      return false;
    }
  }

  // Soft Delete Certificate
  Future<bool> softDeleteCertificate({
    required String documentId,
    required String deletedBy,
  }) async {
    try {
      await _firestore.collection(_collection).doc(documentId).update({
        "status": "Deleted",
        "isDeleted": true,
        "deletedAt": FieldValue.serverTimestamp(),
        "deletedBy": deletedBy,
        "updatedAt": FieldValue.serverTimestamp(),
      });

      await logCertificateActivity(
        certificateId: documentId,
        action: "Certificate Deleted",
        performedBy: deletedBy,
      );

      return true;
    } catch (e) {
      return false;
    }
  }

  // ==================== PART 7: UPDATE CERTIFICATE STATUS ====================

  Future<bool> updateCertificateStatus({
    required String documentId,
    required String status,
  }) async {
    try {
      await _firestore.collection(_collection).doc(documentId).update({
        "status": status,
        "updatedAt": FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  // ==================== PART 8: REGENERATE CERTIFICATE ====================

  Future<bool> regenerateCertificate({
    required String documentId,
    required String regeneratedBy,
  }) async {
    try {
      final doc = await _firestore.collection(_collection).doc(documentId).get();

      if (!doc.exists) {
        return false;
      }

      final data = doc.data()!;
      final currentVersion = data["version"] ?? 1;

      await _firestore.collection(_collection).doc(documentId).update({
        "version": currentVersion + 1,
        "regeneratedAt": FieldValue.serverTimestamp(),
        "regeneratedBy": regeneratedBy,
        "updatedAt": FieldValue.serverTimestamp(),
        "status": "Regenerated",
      });

      await logCertificateActivity(
        certificateId: documentId,
        action: "Certificate Regenerated",
        performedBy: regeneratedBy,
      );

      return true;
    } catch (e) {
      return false;
    }
  }

  // ==================== PART 9: GET ALL CERTIFICATES ====================

  Stream<QuerySnapshot> getAllCertificates() {
    return _firestore
        .collection(_collection)
        .where("isDeleted", isEqualTo: false)
        .snapshots();
  }

  // ==================== PART 10: GET CERTIFICATE COUNT FOR EVENT ====================

  Future<int> getCertificateCountForEvent(String eventId) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where("eventId", isEqualTo: eventId)
          .where("isDeleted", isEqualTo: false)
          .get();

      return snapshot.docs.length;
    } catch (e) {
      return 0;
    }
  }

  // ==================== PART 11: GENERATE CERTIFICATE NUMBER ====================

  Future<String> generateCertificateNumber() async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .orderBy("issueDate", descending: true)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        return "IQRA-2026-000001";
      }

      final lastCert = snapshot.docs.first.data() as Map<String, dynamic>;
      final lastNumber = lastCert["certificateNo"] ?? "";

      if (lastNumber.isEmpty) {
        return "IQRA-2026-000001";
      }

      final parts = lastNumber.split("-");
      if (parts.length != 3) {
        return "IQRA-2026-000001";
      }

      final lastCounter = int.tryParse(parts[2]) ?? 0;
      final newCounter = lastCounter + 1;

      return "IQRA-2026-${newCounter.toString().padLeft(6, '0')}";
    } catch (e) {
      return "IQRA-2026-000001";
    }
  }

  //  Get Certificates with Pagination
  Stream<QuerySnapshot> getCertificatesPaginated({
    required int limit,
    DocumentSnapshot? startAfter,
  }) {
    var query = _firestore
        .collection(_collection)
        .where("isDeleted", isEqualTo: false)
        .orderBy("issueDate", descending: true)
        .limit(limit);

    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }

    return query.snapshots();
  }

  //  Search Certificates
  Stream<QuerySnapshot> searchCertificates(String query) {
    if (query.isEmpty) {
      return getAllCertificates();
    }

    return _firestore
        .collection(_collection)
        .where("isDeleted", isEqualTo: false)
        .orderBy("certificateNo")
        .startAt([query])
        .endAt([query + '\uf8ff'])
        .snapshots();
  }

  //  Get Deleted Certificates
  Stream<QuerySnapshot> getDeletedCertificates() {
    return _firestore
        .collection(_collection)
        .where("isDeleted", isEqualTo: true)
        .orderBy("deletedAt", descending: true)
        .snapshots();
  }

  // ==================== DOWNLOAD COUNT ====================

  Future<bool> incrementDownloadCount({
    required String documentId,
    required String downloadedBy,
  }) async {
    try {
      await _firestore.collection(_collection).doc(documentId).update({
        "downloadCount": FieldValue.increment(1),
        "lastDownloadedAt": FieldValue.serverTimestamp(),
        "lastDownloadedBy": downloadedBy,
        "updatedAt": FieldValue.serverTimestamp(),
      });

      await logCertificateActivity(
        certificateId: documentId,
        action: "Certificate Downloaded",
        performedBy: downloadedBy,
      );

      return true;
    } catch (e) {
      return false;
    }
  }

  // Restore Certificate
  Future<bool> restoreCertificate({
    required String documentId,
  }) async {
    try {
      await _firestore.collection(_collection).doc(documentId).update({
        "isDeleted": false,
        "deletedAt": null,
        "deletedBy": null,
        "status": "Generated",
        "updatedAt": FieldValue.serverTimestamp(),
      });

      await logCertificateActivity(
        certificateId: documentId,
        action: "Certificate Restored",
        performedBy: "Admin",
      );

      return true;
    } catch (e) {
      return false;
    }
  }

  // Get Certificate Download Stats
  Future<Map<String, dynamic>?> getCertificateDownloadStats(String documentId) async {
    try {
      final doc = await _firestore.collection(_collection).doc(documentId).get();
      if (!doc.exists) return null;

      final data = doc.data() as Map<String, dynamic>;
      return {
        "downloadCount": data["downloadCount"] ?? 0,
        "lastDownloadedAt": data["lastDownloadedAt"],
        "lastDownloadedBy": data["lastDownloadedBy"] ?? "",
      };
    } catch (e) {
      return null;
    }
  }

  // ==================== MARK CERTIFICATE VERIFIED ====================

  Future<bool> markCertificateVerified({
    required String documentId,
    required String verifiedBy,
  }) async {
    try {
      await _firestore.collection(_collection).doc(documentId).update({
        "isVerified": true,
        "verifiedAt": FieldValue.serverTimestamp(),
        "verifiedBy": verifiedBy,
        "updatedAt": FieldValue.serverTimestamp(),
      });

      await logCertificateActivity(
        certificateId: documentId,
        action: "Certificate Verified",
        performedBy: verifiedBy,
      );

      return true;
    } catch (e) {
      return false;
    }
  }

  // ==================== CHECK VERIFIED STATUS ====================

  Future<bool> isCertificateVerified({
    required String documentId,
  }) async {
    try {
      final doc = await _firestore.collection(_collection).doc(documentId).get();

      if (!doc.exists) return false;

      final data = doc.data()!;

      return data["isVerified"] ?? false;
    } catch (e) {
      return false;
    }
  }

  //  Get Activity Logs
  Stream<QuerySnapshot> getActivityLogs(String certificateId) {
    return _firestore
        .collection(_collection)
        .doc(certificateId)
        .collection("logs")
        .orderBy("timestamp", descending: true)
        .snapshots();
  }
}