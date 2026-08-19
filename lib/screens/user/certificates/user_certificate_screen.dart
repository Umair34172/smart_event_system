import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../models/ certificate_model.dart';
import '../../../services/certificate_service.dart';
import '../../../services/pdf_service.dart';
import '../../../utils/app_colors.dart';

class UserCertificateScreen extends StatefulWidget {
  const UserCertificateScreen({super.key});

  @override
  State<UserCertificateScreen> createState() =>
      _UserCertificateScreenState();
}

class _UserCertificateScreenState
    extends State<UserCertificateScreen> {
  final CertificateService _certificateService = CertificateService();
  final PdfService _pdfService = PdfService();
  final TextEditingController _searchController = TextEditingController();
  final User? currentUser = FirebaseAuth.instance.currentUser;
  String _search = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ==================== USER CERTIFICATES STREAM ====================

  Stream<List<CertificateModel>> get userCertificates {
    if (currentUser == null) {
      return const Stream.empty();
    }

    return _certificateService
        .getUserCertificates(currentUser!.uid)
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return CertificateModel.fromMap(
          doc.data() as Map<String, dynamic>,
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

    final query = _search.toLowerCase().trim();

    return certificates.where((certificate) {
      return certificate.eventTitle.toLowerCase().contains(query) ||
          certificate.certificateNo.toLowerCase().contains(query);
    }).toList();
  }

  // ==================== REFRESH ====================

  Future<void> _refresh() async {
    setState(() {});
    await Future.delayed(const Duration(milliseconds: 700));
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
            "My Certificates",
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            "View, download and verify all your event certificates.",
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
            color: Colors.black.withAlpha(13),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 23,
            backgroundColor: color.withAlpha(30),
            child: Icon(
              icon,
              color: color,
            ),
          ),
          const SizedBox(height: 10),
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
    return StreamBuilder<List<CertificateModel>>(
      stream: userCertificates,
      builder: (_, snapshot) {
        final certificates = snapshot.data ?? [];
        final verified = certificates
            .where((e) => e.isVerified == true)
            .length;

        return Row(
          children: [
            Expanded(
              child: _statCard(
                title: "Certificates",
                value: certificates.length.toString(),
                icon: Icons.workspace_premium,
                color: Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _statCard(
                title: "Verified",
                value: verified.toString(),
                icon: Icons.verified,
                color: Colors.green,
              ),
            ),
          ],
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
        hintText: "Search by Event or Certificate No",
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _search.isEmpty
            ? null
            : IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () {
            _searchController.clear();
            setState(() {
              _search = '';
            });
          },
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

  // ==================== EMPTY STATE ====================

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        children: [
          Icon(
            Icons.workspace_premium_outlined,
            size: 90,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 18),
          const Text(
            "No Certificates Found",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Attend events to receive certificates.",
            style: TextStyle(
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  // ==================== DOWNLOAD CERTIFICATE ====================

  Future<void> _downloadCertificate(CertificateModel certificate) async {
    try {
      // Show loading indicator
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 12),
              Text("Generating PDF..."),
            ],
          ),
          duration: Duration(seconds: 30),
        ),
      );

      final file = await _pdfService.generateCertificatePdf(certificate);
      await _pdfService.openPdf(file);

      if (!mounted) return;

      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("✅ Certificate downloaded successfully!"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("❌ Error: ${e.toString()}"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ==================== SHARE CERTIFICATE ====================

  Future<void> _shareCertificate(CertificateModel certificate) async {
    try {
      // Show loading indicator
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 12),
              Text("Preparing to share..."),
            ],
          ),
          duration: Duration(seconds: 30),
        ),
      );

      final file = await _pdfService.generateCertificatePdf(certificate);
      await _pdfService.sharePdf(file);

      if (!mounted) return;

      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("✅ Certificate shared successfully!"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("❌ Error: ${e.toString()}"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ==================== CERTIFICATE CARD ====================

  Widget _certificateCard(CertificateModel certificate) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ================= HEADER =================
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.primary.withAlpha(25),
                child: const Icon(
                  Icons.workspace_premium,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      certificate.eventTitle,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      certificate.certificateNo,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.green.withAlpha(25),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  certificate.status,
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // ================= VERIFIED BADGE =================
          Row(
            children: [
              Icon(
                certificate.isVerified
                    ? Icons.verified
                    : Icons.error_outline,
                color: certificate.isVerified
                    ? Colors.blue
                    : Colors.orange,
                size: 18,
              ),
              const SizedBox(width: 5),
              Text(
                certificate.isVerified
                    ? "Verified Certificate"
                    : "Pending Verification",
                style: TextStyle(
                  color: certificate.isVerified
                      ? Colors.blue
                      : Colors.orange,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // ================= ISSUE DATE =================
          Row(
            children: [
              const Icon(
                Icons.calendar_today,
                size: 15,
                color: Colors.grey,
              ),
              const SizedBox(width: 5),
              Text(
                certificate.issueDate != null
                    ? "${certificate.issueDate!.day}/${certificate.issueDate!.month}/${certificate.issueDate!.year}"
                    : "No Date",
                style: TextStyle(
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // ================= ACTION BUTTONS =================
          Row(
            children: [
              // ✅ Preview Button
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        "/certificate_preview",
                        arguments: certificate,
                      );
                    },
                    icon: const Icon(Icons.visibility, size: 18),
                    label: const Text(
                      "Preview",
                      style: TextStyle(
                        fontSize: 13,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),

              // ✅ Download Button - Direct Download
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: ElevatedButton.icon(
                    onPressed: () => _downloadCertificate(certificate),
                    icon: const Icon(Icons.download, size: 18),
                    label: const Text(
                      "Download",
                      style: TextStyle(
                        fontSize: 13,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),

              // ✅ Share Button - Direct Share
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: OutlinedButton.icon(
                    onPressed: () => _shareCertificate(certificate),
                    icon: const Icon(Icons.share, size: 18),
                    label: const Text(
                      "Share",
                      style: TextStyle(
                        fontSize: 13,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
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
      stream: userCertificates,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          print("Firestore Error: ${snapshot.error}");

          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Text(
                "Error: ${snapshot.error}",
                style: const TextStyle(color: Colors.red),
              ),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return _buildEmptyState();
        }

        final certificates = _filterCertificates(snapshot.data!);

        if (certificates.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              children: [
                Icon(
                  Icons.search_off,
                  size: 60,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 12),
                const Text(
                  "No matching certificates found.",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  "Try another event name or certificate number.",
                  style: TextStyle(
                    color: Colors.grey.shade600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: certificates.length,
          itemBuilder: (_, index) {
            return _certificateCard(certificates[index]);
          },
        );
      },
    );
  }

  // ==================== BUILD ====================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7F8FC),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          physics: const AlwaysScrollableScrollPhysics(),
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