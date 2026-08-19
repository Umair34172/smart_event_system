import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../models/attendance_model.dart';
import '../../../models/ certificate_model.dart';
import '../../../services/attendance_service.dart';
import '../../../services/certificate_service.dart';
import '../../../utils/app_colors.dart';

class AdminGenerateCertificateScreen extends StatefulWidget {
  final String eventId;
  final String eventTitle;

  const AdminGenerateCertificateScreen({
    super.key,
    required this.eventId,
    required this.eventTitle,
  });

  @override
  State<AdminGenerateCertificateScreen> createState() =>
      _AdminGenerateCertificateScreenState();
}

class _AdminGenerateCertificateScreenState
    extends State<AdminGenerateCertificateScreen> {
  final AttendanceService _attendanceService = AttendanceService();
  final CertificateService _certificateService = CertificateService();

  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = "";

  bool _isGenerating = false;


  final Set<String> _selectedUsers = {};
  bool _selectAll = false;


  int _totalCertificates = 0;
  int _generatedCertificates = 0;
  int _skippedCertificates = 0;
  int _failedCertificates = 0;
  List<String> _failedUsers = [];


  Stream<int> get totalAttendanceStream =>
      FirebaseFirestore.instance
          .collection("attendance")
          .doc(widget.eventId)
          .collection("users")
          .snapshots()
          .map((snapshot) => snapshot.docs.length);

  Stream<int> get generatedCertificatesStream =>
      FirebaseFirestore.instance
          .collection("certificates")
          .where("eventId", isEqualTo: widget.eventId)
          .snapshots()
          .map((snapshot) => snapshot.docs.length);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ==================== CONFIRMATION DIALOG ====================

  Future<bool> _showConfirmationDialog({
    required String title,
    required String message,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text(
                "Continue",
                style: TextStyle(
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  // ==================== STEP 1: SUCCESS DIALOG ====================

  Future<void> _showSuccessDialog({
    required int successCount,
    required int skippedCount,
    required int failedCount,
  }) async {
    if (!mounted) return;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Row(
            children: [
              Icon(
                failedCount > 0 ? Icons.warning : Icons.check_circle,
                color: failedCount > 0 ? Colors.orange : Colors.green,
                size: 30,
              ),
              const SizedBox(width: 10),
              Text(failedCount > 0 ? "Completed with Errors" : "Completed"),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("✅ Generated: $successCount"),
              if (skippedCount > 0)
                Text(
                  "⏭️ Skipped (Already Generated): $skippedCount",
                  style: const TextStyle(color: Colors.orange),
                ),
              if (failedCount > 0)
                Text(
                  "❌ Failed: $failedCount",
                  style: const TextStyle(color: Colors.red),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Close"),
            ),
            if (failedCount > 0)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                ),
                onPressed: () {
                  Navigator.pop(context);
                  _showFailedUsersDialog(_failedUsers);
                },
                child: const Text(
                  "View Failed",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              onPressed: () {
                Navigator.pop(context);
                // TODO: Navigate to Certificate List Screen
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Certificate List coming soon!"),
                  ),
                );
              },
              child: const Text(
                "View Certificates",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  // ==================== STEP 2: FAILED USERS DIALOG ====================

  Future<void> _showFailedUsersDialog(List<String> failedUsers) async {
    if (failedUsers.isEmpty) return;

    await showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Failed Certificates"),
          content: SizedBox(
            width: 350,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: failedUsers.length,
              itemBuilder: (_, index) {
                return ListTile(
                  leading: const Icon(
                    Icons.error,
                    color: Colors.red,
                  ),
                  title: Text(failedUsers[index]),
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
        );
      },
    );
  }

  // ==================== STATISTICS CARDS ====================

  Widget _buildStatisticsCards() {
    return StreamBuilder<int>(
      stream: totalAttendanceStream,
      builder: (context, attendanceSnapshot) {
        return StreamBuilder<int>(
          stream: generatedCertificatesStream,
          builder: (context, certificateSnapshot) {
            final total = attendanceSnapshot.data ?? 0;
            final generated = certificateSnapshot.data ?? 0;
            final remaining = total - generated;

            return Row(
              children: [
                Expanded(
                  child: _statCard(
                    title: "Total",
                    value: total.toString(),
                    color: Colors.blue,
                    icon: Icons.people,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _statCard(
                    title: "Generated",
                    value: generated.toString(),
                    color: Colors.green,
                    icon: Icons.workspace_premium,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _statCard(
                    title: "Remaining",
                    value: remaining.toString(),
                    color: Colors.orange,
                    icon: Icons.pending_actions,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ==================== STAT CARD ====================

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
            radius: 22,
            backgroundColor: color.withOpacity(.12),
            child: Icon(
              icon,
              color: color,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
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

  // ==================== HEADER ====================

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Generate Certificates",
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            widget.eventTitle,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  // ==================== SEARCH ====================

  Widget _buildSearchBox() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() {
          _searchQuery = value.toLowerCase().trim();
        });
      },
      decoration: InputDecoration(
        hintText: "Search attendee...",
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () {
            setState(() {
              _searchQuery = "";
              _searchController.clear();
            });
          },
        )
            : null,
      ),
    );
  }

  // ==================== ACTION BAR ====================

  Widget _buildActionBar(List<AttendanceModel> attendees) {
    final selectedCount = _selectedUsers.length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      // Professional Column Layout to avoid overflow
      child: Column(
        children: [
          // First Row: Select All + Selected Count
          Row(
            children: [
              Checkbox(
                value: _selectAll,
                activeColor: AppColors.primary,
                onChanged: _isGenerating ? null : (_) => _toggleSelectAll(attendees),
              ),
              const SizedBox(width: 4),
              Text(
                "Select All",
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 13,
                ),
              ),
              const Spacer(),
              Text(
                "$selectedCount Selected",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Second Row: Generate Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isGenerating || selectedCount == 0
                      ? null
                      : () async {
                    final ok = await _showConfirmationDialog(
                      title: "Generate Certificates",
                      message:
                      "Generate certificates for selected attendees?",
                    );
                    if (!ok) return;
                    await generateSelectedCertificates(attendees);
                  },
                  icon: const Icon(Icons.workspace_premium, size: 18),
                  label: const Text("Generate Selected"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isGenerating
                      ? null
                      : () async {
                    final ok = await _showConfirmationDialog(
                      title: "Generate All",
                      message:
                      "Generate certificates for all attendees?",
                    );
                    if (!ok) return;
                    await generateAllCertificates(attendees);
                  },
                  icon: const Icon(Icons.select_all, size: 18),
                  label: const Text("Generate All"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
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

  // ==================== SELECTION METHODS ====================

  void _toggleSelection(String uid) {
    if (_isGenerating) return;
    setState(() {
      if (_selectedUsers.contains(uid)) {
        _selectedUsers.remove(uid);
      } else {
        _selectedUsers.add(uid);
      }
      _selectAll = false;
    });
  }

  void _toggleSelectAll(List<AttendanceModel> attendees) {
    if (_isGenerating) return;
    setState(() {
      if (_selectAll) {
        _selectedUsers.clear();
        _selectAll = false;
      } else {
        _selectedUsers.clear();
        for (final user in attendees) {
          _selectedUsers.add(user.uid);
        }
        _selectAll = true;
      }
    });
  }

  // ==================== CERTIFICATE NUMBER GENERATOR ====================

  String _generateCertificateNumber() {
    final now = DateTime.now();
    final unique = now.microsecondsSinceEpoch.toString().substring(8);
    return "IQRA-${now.year}-$unique";
  }

  // ==================== GENERATE SINGLE CERTIFICATE ====================

  Future<bool> _generateSingleCertificate(AttendanceModel attendee) async {
    try {
      final alreadyExists = await _certificateService.certificateExists(
        uid: attendee.uid,
        eventId: widget.eventId,
      );

      if (alreadyExists) {
        return false;
      }

      final certNo = await _certificateService.generateCertificateNumber();

      final certificate = CertificateModel(
        id: "",
        certificateNo: certNo,
        uid: attendee.uid,
        userName: attendee.name,
        email: attendee.email,
        eventId: widget.eventId,
        eventTitle: widget.eventTitle,
        attendanceStatus: "Present",
        generatedBy: FirebaseAuth.instance.currentUser?.uid ?? "",
        status: "Generated",
        pdfUrl: null,
        issueDate: DateTime.now(),
      );

      return await _certificateService.generateCertificate(
        certificate: certificate,
      );
    } catch (e) {
      return false;
    }
  }

  // ==================== GENERATE SELECTED ====================

  Future<void> generateSelectedCertificates(
      List<AttendanceModel> attendees) async {
    setState(() {
      _isGenerating = true;
      _totalCertificates = _selectedUsers.length;
      _generatedCertificates = 0;
      _skippedCertificates = 0;
      _failedCertificates = 0;
      _failedUsers = [];
    });

    for (final attendee in attendees) {
      if (_selectedUsers.contains(attendee.uid)) {
        final success = await _generateSingleCertificate(attendee);
        if (success) {
          setState(() => _generatedCertificates++);
        } else {
          final exists = await _certificateService.certificateExists(
            uid: attendee.uid,
            eventId: widget.eventId,
          );
          if (exists) {
            setState(() => _skippedCertificates++);
          } else {
            setState(() {
              _failedCertificates++;
              _failedUsers.add(attendee.name);
            });
          }
        }
      }
    }

    if (!mounted) return;

    setState(() {
      _isGenerating = false;
      _selectedUsers.clear();
      _selectAll = false;
    });

    await _showSuccessDialog(
      successCount: _generatedCertificates,
      skippedCount: _skippedCertificates,
      failedCount: _failedCertificates,
    );
  }

  // ==================== GENERATE ALL ====================

  Future<void> generateAllCertificates(
      List<AttendanceModel> attendees) async {
    setState(() {
      _isGenerating = true;
      _totalCertificates = attendees.length;
      _generatedCertificates = 0;
      _skippedCertificates = 0;
      _failedCertificates = 0;
      _failedUsers = [];
    });

    for (final attendee in attendees) {
      final success = await _generateSingleCertificate(attendee);
      if (success) {
        setState(() => _generatedCertificates++);
      } else {
        final exists = await _certificateService.certificateExists(
          uid: attendee.uid,
          eventId: widget.eventId,
        );
        if (exists) {
          setState(() => _skippedCertificates++);
        } else {
          setState(() {
            _failedCertificates++;
            _failedUsers.add(attendee.name);
          });
        }
      }
    }

    if (!mounted) return;

    setState(() {
      _isGenerating = false;
      _selectedUsers.clear();
      _selectAll = false;
    });

    await _showSuccessDialog(
      successCount: _generatedCertificates,
      skippedCount: _skippedCertificates,
      failedCount: _failedCertificates,
    );
  }

  // ==================== LOADING OVERLAY ====================

  Widget _loadingOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.45),
      child: const Center(
        child: Card(
          elevation: 8,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 30,
              vertical: 25,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 20),
                Text(
                  "Generating Certificates...",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  "Please wait",
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==================== ATTENDEE CARD ====================

  Widget _attendeeCard(AttendanceModel attendee) {
    return FutureBuilder<bool>(
      future: _certificateService.certificateExists(
        uid: attendee.uid,
        eventId: widget.eventId,
      ),
      builder: (context, snapshot) {
        final generated = snapshot.data ?? false;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Checkbox(
                  value: _selectedUsers.contains(attendee.uid),
                  activeColor: AppColors.primary,
                  onChanged: _isGenerating ? null : (_) => _toggleSelection(attendee.uid),
                ),
                const SizedBox(width: 4),
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.primary.withOpacity(.15),
                  child: Text(
                    attendee.name.isNotEmpty
                        ? attendee.name[0].toUpperCase()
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
                        attendee.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        attendee.email,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                if (generated)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: Colors.green,
                          size: 16,
                        ),
                        SizedBox(width: 4),
                        Text(
                          "Generated",
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ElevatedButton(
                    onPressed: _isGenerating
                        ? null
                        : () async {
                      final success = await _generateSingleCertificate(attendee);
                      if (success) {
                        setState(() {});
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Certificate generated!"),
                            backgroundColor: Colors.green,
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Failed to generate certificate."),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                    ),
                    child: const Text(
                      "Generate",
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==================== ATTENDANCE LIST ====================

  Widget _buildAttendanceList() {
    return StreamBuilder<QuerySnapshot>(
      stream: _attendanceService.getAttendanceByEvent(widget.eventId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return const Center(
            child: Text("Something went wrong."),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
            child: Text(
              "No attendance records found.",
              style: TextStyle(
                color: Colors.grey,
              ),
            ),
          );
        }

        final attendanceList = snapshot.data!.docs
            .map(
              (doc) => AttendanceModel.fromMap(
            doc.data() as Map<String, dynamic>,
          ),
        )
            .where((attendance) => attendance.status == "Present")
            .toList();

        final filteredList = attendanceList.where((attendance) {
          final search = _searchQuery.toLowerCase();

          return attendance.name.toLowerCase().contains(search) ||
              attendance.email.toLowerCase().contains(search);
        }).toList();

        if (filteredList.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                "No matching attendee found.",
                style: TextStyle(color: Colors.grey),
              ),
            ),
          );
        }

        return Column(
          children: [
            // Statistics Cards - Scrollable horizontally
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              child: Row(
                children: [
                  _statCard(
                    title: "Total",
                    value: attendanceList.length.toString(),
                    color: Colors.blue,
                    icon: Icons.people,
                  ),
                  const SizedBox(width: 10),
                  _statCard(
                    title: "Generated",
                    value: attendanceList.length.toString(),
                    color: Colors.green,
                    icon: Icons.workspace_premium,
                  ),
                  const SizedBox(width: 10),
                  _statCard(
                    title: "Remaining",
                    value: "0",
                    color: Colors.orange,
                    icon: Icons.pending_actions,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _buildActionBar(filteredList),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredList.length,
                itemBuilder: (context, index) {
                  final attendee = filteredList[index];
                  return _attendeeCard(attendee);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  // ==================== BUILD ====================

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          backgroundColor: const Color(0xffF7F8FC),
          appBar: AppBar(
            title: const Text(
              "Certificates",
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            elevation: 0,
          ),
          body: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                _buildHeader(),
                const SizedBox(height: 16),
                _buildSearchBox(),
                const SizedBox(height: 12),
                Expanded(
                  child: _buildAttendanceList(),
                ),
              ],
            ),
          ),
        ),
        if (_isGenerating) _loadingOverlay(),
      ],
    );
  }
}