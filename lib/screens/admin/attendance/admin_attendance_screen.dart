import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../../models/attendance_model.dart';
import '../../../services/attendance_service.dart';
import '../../../services/export_service.dart';
import '../../../utils/app_colors.dart';

class AdminAttendanceScreen extends StatefulWidget {
  final String eventId;
  final String eventTitle;

  const AdminAttendanceScreen({
    super.key,
    required this.eventId,
    required this.eventTitle,
  });

  @override
  State<AdminAttendanceScreen> createState() =>
      _AdminAttendanceScreenState();
}

class _AdminAttendanceScreenState
    extends State<AdminAttendanceScreen> {
  final AttendanceService _attendanceService = AttendanceService();
  final ExportService _exportService = ExportService();
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() {});
  }

  // ==================== EXPORT METHODS ====================

  Future<void> _showExportDialog() async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Export Attendance",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: const Icon(
                    Icons.picture_as_pdf,
                    color: Colors.red,
                  ),
                  title: const Text("Export as PDF"),
                  onTap: () async {
                    Navigator.pop(context);
                    await _exportPDF();
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.table_chart,
                    color: Colors.green,
                  ),
                  title: const Text("Export as CSV"),
                  onTap: () async {
                    Navigator.pop(context);
                    await _exportCSV();
                  },
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showLoading() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: Row(
            children: [
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                ),
              ),
              const SizedBox(width: 20),
              const Expanded(
                child: Text(
                  "Preparing export...",
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _exportCSV() async {
    _showLoading();

    try {
      await _exportService.exportAttendanceCSV(
        eventId: widget.eventId,
        eventTitle: widget.eventTitle,
      );

      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "CSV exported successfully.",
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Export failed: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _exportPDF() async {
    _showLoading();

    try {
      final file = await _exportService.exportAttendancePDF(
        eventId: widget.eventId,
        eventTitle: widget.eventTitle,
      );

      if (!mounted) return;

      Navigator.pop(context);

      await Share.shareXFiles(
        [XFile(file.path)],
        text: "Attendance Report - ${widget.eventTitle}",
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "PDF Attendance Report exported successfully.",
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Export failed.\n${e.toString().replaceFirst("Exception: ", "")}",
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ==================== BUILD ====================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7F8FC),
      appBar: AppBar(
        title: const Text(
          "Attendance",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: _showExportDialog,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 16),

              // ===== STATS ROW (2 Cards) =====
              Row(
                children: [
                  Expanded(
                    child: _buildStatCardWithValue(
                      icon: Icons.assignment_turned_in,
                      title: "Attendance",
                      stream: FirebaseFirestore.instance
                          .collection("attendance")
                          .doc(widget.eventId)
                          .collection("users")
                          .where("status", isEqualTo: "Present")
                          .snapshots(),
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCardWithValue(
                      icon: Icons.app_registration,
                      title: "Registrations",
                      stream: FirebaseFirestore.instance
                          .collection("events")
                          .doc(widget.eventId)
                          .collection("registeredUsers")
                          .snapshots(),
                      color: Colors.purple,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // ===== EVENT TITLE =====
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  widget.eventTitle,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // ===== SEARCH =====
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: "Search by name or email...",
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      FocusScope.of(context).unfocus();
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    },
                  )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // ===== ATTENDANCE LIST =====
              _buildAttendanceList(),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== WIDGETS ====================

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Attendance Dashboard",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          SizedBox(height: 8),
          Text(
            "Monitor attendance records, statistics and event participation.",
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  // ✅ FIXED: Stat Card with custom value (no overflow)
  Widget _buildStatCardWithValue({
    required IconData icon,
    required String title,
    required Stream<QuerySnapshot> stream,
    required Color color,
  }) {
    return StreamBuilder<QuerySnapshot>(
      stream: stream,
      builder: (context, snapshot) {
        int count = 0;
        if (snapshot.hasData) {
          count = snapshot.data!.docs.length;
        }

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                blurRadius: 6,
                color: Colors.black.withOpacity(.05),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: color.withOpacity(.15),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 10),
              Text(
                "$count",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAttendanceList() {
    return StreamBuilder<QuerySnapshot>(
      stream: _attendanceService.getAttendanceByEvent(widget.eventId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Text(
                "No Attendance Yet",
                style: TextStyle(color: Colors.grey),
              ),
            ),
          );
        }

        final docs = snapshot.data!.docs;
        final searchLower = _searchQuery.toLowerCase().trim();

        final attendance = docs
            .map((e) => AttendanceModel.fromMap(e.data() as Map<String, dynamic>))
            .where((user) {
          if (searchLower.isEmpty) {
            return true;
          }
          return user.name.toLowerCase().contains(searchLower) ||
              user.email.toLowerCase().contains(searchLower);
        })
            .toList();

        if (attendance.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.search_off,
                  size: 70,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 15),
                Text(
                  "No matching records",
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Try adjusting your search terms",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: attendance.length,
          itemBuilder: (context, index) {
            final model = attendance[index];
            return _attendanceCard(model);
          },
        );
      },
    );
  }

  Widget _attendanceCard(AttendanceModel model) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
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
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.primary.withOpacity(0.1),
            child: Text(
              model.name.isNotEmpty ? model.name[0].toUpperCase() : "U",
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  model.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  model.email,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
                if (model.scannedAt != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    _formatTime(model.scannedAt!),
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: model.status == "Present"
                  ? Colors.green.withOpacity(0.1)
                  : Colors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              model.status,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: model.status == "Present"
                    ? Colors.green
                    : Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    if (dateTime.isAfter(today)) {
      return "Today ${_formatTimeOnly(dateTime)}";
    } else if (dateTime.isAfter(yesterday)) {
      return "Yesterday ${_formatTimeOnly(dateTime)}";
    } else {
      return "${dateTime.day}/${dateTime.month}/${dateTime.year} ${_formatTimeOnly(dateTime)}";
    }
  }

  String _formatTimeOnly(DateTime dateTime) {
    int hour = dateTime.hour % 12;
    if (hour == 0) {
      hour = 12;
    }
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final amPm = dateTime.hour >= 12 ? "PM" : "AM";
    return "$hour:$minute $amPm";
  }
}