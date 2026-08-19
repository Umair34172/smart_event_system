import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../models/ certificate_model.dart';
import '../../../services/certificate_service.dart';
import '../../../utils/app_colors.dart';

class AdminCertificateListScreen extends StatefulWidget {
  const AdminCertificateListScreen({super.key});

  @override
  State<AdminCertificateListScreen> createState() =>
      _AdminCertificateListScreenState();
}

class _AdminCertificateListScreenState
    extends State<AdminCertificateListScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final CertificateService _certificateService = CertificateService();
  final TextEditingController _searchController = TextEditingController();
  String _search = '';
  bool _isDeleting = false;
  bool _isRegenerating = false;
  bool _isRestoring = false;
  bool _isVerifying = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ==================== STATISTICS STREAMS ====================

  Stream<int> get totalCertificatesStream =>
      _firestore
          .collection("certificates")

          .snapshots()
          .map((event) => event.docs.length);

  Stream<int> get totalEventsStream =>
      _firestore
          .collection("events")
          .snapshots()
          .map((event) => event.docs.length);

  Stream<int> get totalUsersStream =>
      _firestore
          .collection("users")
          .snapshots()
          .map((event) => event.docs.length);

  // ==================== CERTIFICATES STREAM ====================

  Stream<List<CertificateModel>> get certificatesStream {
    return _firestore
        .collection("certificates")

        .orderBy("issueDate", descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return CertificateModel.fromMap(
          doc.data(),
          doc.id,
        );
      }).toList();
    });
  }

  // ==================== SEARCH FILTER ====================

  List<CertificateModel> _filterCertificates(
      List<CertificateModel> certificates,
      ) {
    if (_search.trim().isEmpty) {
      return certificates;
    }

    final query = _search.toLowerCase();

    return certificates.where((certificate) {
      return certificate.userName.toLowerCase().contains(query) ||
          certificate.email.toLowerCase().contains(query) ||
          certificate.certificateNo.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _refresh() async {
    setState(() {});
    await Future.delayed(const Duration(milliseconds: 400));
  }

  // ==================== HEADER ====================

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Certificate Management",
            style: TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 10),
          Text(
            "Manage, search and regenerate event certificates.",
            style: TextStyle(
              color: Colors.white70,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  // ==================== STATISTICS CARD ====================

  Widget _statCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.05),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: color.withOpacity(.12),
            child: Icon(
              icon,
              color: color,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 24,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  // ==================== STATISTICS SECTION ====================

  Widget _buildStatistics() {
    return StreamBuilder<int>(
      stream: totalCertificatesStream,
      builder: (_, certificateSnapshot) {
        return StreamBuilder<int>(
          stream: totalEventsStream,
          builder: (_, eventSnapshot) {
            return StreamBuilder<int>(
              stream: totalUsersStream,
              builder: (_, userSnapshot) {
                if (!certificateSnapshot.hasData ||
                    !eventSnapshot.hasData ||
                    !userSnapshot.hasData) {
                  return Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(.05),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: const Column(
                            children: [
                              SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                              SizedBox(height: 12),
                              Text(
                                "Loading...",
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(.05),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: const Column(
                            children: [
                              SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                              SizedBox(height: 12),
                              Text(
                                "Loading...",
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(.05),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: const Column(
                            children: [
                              SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                              SizedBox(height: 12),
                              Text(
                                "Loading...",
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(
                      child: _statCard(
                        title: "Certificates",
                        value: "${certificateSnapshot.data ?? 0}",
                        icon: Icons.workspace_premium,
                        color: Colors.orange,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _statCard(
                        title: "Events",
                        value: "${eventSnapshot.data ?? 0}",
                        icon: Icons.event,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _statCard(
                        title: "Users",
                        value: "${userSnapshot.data ?? 0}",
                        icon: Icons.people,
                        color: Colors.green,
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  // ==================== SEARCH BOX ====================

  Widget _buildSearchBox() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() {
          _search = value;
        });
      },
      decoration: InputDecoration(
        hintText: "Search by Name, Email or Certificate No",
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _search.isEmpty
            ? null
            : IconButton(
          onPressed: () {
            _searchController.clear();
            setState(() {
              _search = '';
            });
          },
          icon: const Icon(Icons.clear),
        ),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  // ==================== CERTIFICATE CARD ====================

  Widget _certificateCard(CertificateModel certificate) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.primary.withOpacity(0.1),
                child: Text(
                  certificate.userName.isNotEmpty
                      ? certificate.userName[0].toUpperCase()
                      : "U",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      certificate.userName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      certificate.eventTitle,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      "Generated",
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // ✅ Popup Menu Button
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      switch (value) {
                        case "verify":
                          _verifyCertificate(certificate);
                          break;
                        case "history":
                          _showActivityLogs(certificate);
                          break;
                        case "delete":
                          _showDeleteDialog(certificate);
                          break;
                        case "restore":
                          _showRestoreDialog(certificate);
                          break;
                      }
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: "verify",
                        child: Text("Verify Certificate"),
                      ),
                      const PopupMenuItem(
                        value: "history",
                        child: Text("View Activity Logs"),
                      ),
                      const PopupMenuItem(
                        value: "delete",
                        child: Text("Delete"),
                      ),
                      const PopupMenuItem(
                        value: "restore",
                        child: Text("Restore"),
                      ),
                    ],
                    icon: const Icon(Icons.more_vert, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              const Icon(Icons.confirmation_number, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  certificate.certificateNo,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                certificate.issueDate != null
                    ? "${certificate.issueDate!.day}/${certificate.issueDate!.month}/${certificate.issueDate!.year}"
                    : "No Date",
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 12,
                ),
              ),
            ],
          ),

          // ✅ Verified Status Badge
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (certificate.isVerified)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified,
                        color: Colors.blue,
                        size: 14,
                      ),
                      SizedBox(width: 4),
                      Text(
                        "Verified",
                        style: TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              if (!certificate.isVerified)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    "Not Verified",
                    style: TextStyle(
                      color: Colors.orange,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              // ✅ Deleted Badge
              if (certificate.isDeleted)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    "Deleted",
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
            ],
          ),

          // ✅ Download Counter & Version
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.download,
                size: 16,
                color: Colors.grey,
              ),
              const SizedBox(width: 5),
              Text(
                "${certificate.downloadCount}",
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.layers,
                size: 16,
                color: Colors.grey,
              ),
              const SizedBox(width: 5),
              Text(
                "v${certificate.version}",
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              // ✅ View Button - Always Visible
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    _showCertificateDetails(certificate);
                  },
                  icon: const Icon(Icons.visibility, size: 14),
                  label: const Text(
                    "View",
                    style: TextStyle(fontSize: 11),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.blue,
                    side: const BorderSide(color: Colors.blue),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    minimumSize: const Size(0, 32),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),

              // ✅ Regenerate Button - Only if NOT deleted
              if (!certificate.isDeleted)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      _showRegenerateDialog(certificate);
                    },
                    icon: const Icon(Icons.refresh, size: 14),
                    label: const Text(
                      "Regenerate",
                      style: TextStyle(fontSize: 11),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.orange,
                      side: const BorderSide(color: Colors.orange),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      minimumSize: const Size(0, 32),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ),
              const SizedBox(width: 4),

              // ✅ Delete Button - Only if NOT deleted
              if (!certificate.isDeleted)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      _showDeleteDialog(certificate);
                    },
                    icon: const Icon(Icons.delete, size: 14),
                    label: const Text(
                      "Delete",
                      style: TextStyle(fontSize: 11),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      minimumSize: const Size(0, 32),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ),

              // ✅ Restore Button - Only if DELETED
              if (certificate.isDeleted)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      _showRestoreDialog(certificate);
                    },
                    icon: const Icon(Icons.restore, size: 14),
                    label: const Text(
                      "Restore",
                      style: TextStyle(fontSize: 11),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.green,
                      side: const BorderSide(color: Colors.green),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      minimumSize: const Size(0, 32),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ==================== CERTIFICATE LIST ====================

  Widget _buildCertificateList() {
    return StreamBuilder<List<CertificateModel>>(
      stream: certificatesStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 60,
                  color: Colors.red,
                ),
                const SizedBox(height: 10),
                Text("Error: ${snapshot.error}"),
              ],
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.workspace_premium_outlined,
                  size: 90,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 15),
                Text(
                  "No Certificates Yet",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "Generate certificates after\nsuccessful attendance.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          );
        }

        final certificates = _filterCertificates(snapshot.data!);

        if (certificates.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                "No matching certificates found.",
                style: TextStyle(color: Colors.grey),
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: certificates.length,
          itemBuilder: (context, index) {
            return _certificateCard(certificates[index]);
          },
        );
      },
    );
  }

  // ==================== VIEW DETAILS DIALOG ====================

  void _showCertificateDetails(CertificateModel certificate) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text("Certificate Details"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _detailRow("Certificate No", certificate.certificateNo),
            const SizedBox(height: 8),
            _detailRow("User", certificate.userName),
            const SizedBox(height: 8),
            _detailRow("Email", certificate.email),
            const SizedBox(height: 8),
            _detailRow("Event", certificate.eventTitle),
            const SizedBox(height: 8),
            _detailRow("Status", certificate.status),
            const SizedBox(height: 8),
            _detailRow("Version", "v${certificate.version}"),
            const SizedBox(height: 8),
            _detailRow("Downloads", certificate.downloadCount.toString()),
            const SizedBox(height: 8),
            _detailRow("Verified", certificate.isVerified ? "Yes ✅" : "No ❌"),
            const SizedBox(height: 8),
            _detailRow(
              "Deleted",
              certificate.isDeleted ? "Yes" : "No",
            ),
            const SizedBox(height: 8),
            _detailRow(
              "Issue Date",
              certificate.issueDate != null
                  ? "${certificate.issueDate!.day}/${certificate.issueDate!.month}/${certificate.issueDate!.year}"
                  : "N/A",
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
        ),
        Expanded(
          child: Text(value),
        ),
      ],
    );
  }

  // ==================== VERIFY CERTIFICATE ====================

  Future<void> _verifyCertificate(CertificateModel certificate) async {
    setState(() => _isVerifying = true);

    try {
      final success = await _certificateService.markCertificateVerified(
        documentId: certificate.id,
        verifiedBy: "Admin",
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: success ? Colors.green : Colors.red,
          content: Text(
            success
                ? "Certificate verified successfully."
                : "Verification failed.",
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isVerifying = false);
      }
    }
  }

  // ==================== ACTIVITY LOGS ====================

  void _showActivityLogs(CertificateModel certificate) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text("Activity Logs"),
        content: SizedBox(
          width: 400,
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection("certificates")
                .doc(certificate.id)
                .collection("logs")
                .orderBy(
              "timestamp",
              descending: true,
            )
                .snapshots(),
            builder: (_, snapshot) {
              if (!snapshot.hasData) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              final docs = snapshot.data!.docs;

              if (docs.isEmpty) {
                return const Center(
                  child: Text("No Activity Found"),
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                itemCount: docs.length,
                itemBuilder: (_, index) {
                  final log = docs[index].data() as Map<String, dynamic>;

                  return ListTile(
                    leading: const Icon(
                      Icons.history,
                    ),
                    title: Text(
                      log["action"] ?? "",
                    ),
                    subtitle: Text(
                      log["performedBy"] ?? "",
                    ),
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  // ==================== REGENERATE DIALOG ====================

  void _showRegenerateDialog(CertificateModel certificate) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text("Regenerate Certificate"),
        content: Text(
          "Are you sure you want to regenerate certificate for\n${certificate.userName}?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
            ),
            onPressed: () async {
              Navigator.pop(context);
              await _performRegenerate(certificate);
            },
            child: const Text(
              "Regenerate",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== REGENERATE METHOD ====================

  Future<void> _performRegenerate(CertificateModel certificate) async {
    setState(() => _isRegenerating = true);

    try {
      final success = await _certificateService.regenerateCertificate(
        documentId: certificate.id,
        regeneratedBy: "Admin",
      );

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Certificate regenerated successfully!"),
            backgroundColor: Colors.green,
          ),
        );
        await _refresh();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Failed to regenerate certificate."),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isRegenerating = false);
      }
    }
  }

  // ==================== DELETE DIALOG ====================

  void _showDeleteDialog(CertificateModel certificate) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text("Delete Certificate"),
        content: Text(
          "Are you sure you want to delete certificate for\n${certificate.userName}?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () async {
              Navigator.pop(context);
              final success = await _certificateService.softDeleteCertificate(
                documentId: certificate.id,
                deletedBy: "Admin",
              );

              if (!mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: success ? Colors.green : Colors.red,
                  content: Text(
                    success
                        ? "Certificate deleted successfully."
                        : "Failed to delete certificate.",
                  ),
                ),
              );
            },
            child: const Text(
              "Delete",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== RESTORE DIALOG ====================

  void _showRestoreDialog(CertificateModel certificate) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text("Restore Certificate"),
        content: Text(
          "Do you want to restore the certificate of\n${certificate.userName}?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
            ),
            onPressed: () async {
              Navigator.pop(context);

              final success = await _certificateService.restoreCertificate(
                documentId: certificate.id,
              );

              if (!mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: success ? Colors.green : Colors.red,
                  content: Text(
                    success
                        ? "Certificate restored successfully."
                        : "Failed to restore certificate.",
                  ),
                ),
              );
            },
            child: const Text(
              "Restore",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== BUILD ====================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7F8FC),
      appBar: AppBar(
        title: const Text(
          "Certificates",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.pushNamed(context, '/attendance_events');
            },
          ),
          if (_isDeleting || _isRegenerating || _isRestoring || _isVerifying)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                ),
              ),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              _buildStatistics(),
              const SizedBox(height: 20),
              _buildSearchBox(),
              const SizedBox(height: 20),
              _buildCertificateList(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}