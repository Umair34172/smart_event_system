import 'package:flutter/material.dart';

import '../../../models/ certificate_model.dart';
import '../../../utils/app_colors.dart';

class CertificateDetailsScreen extends StatefulWidget {
  final CertificateModel certificate;

  const CertificateDetailsScreen({
    super.key,
    required this.certificate,
  });

  @override
  State<CertificateDetailsScreen> createState() =>
      _CertificateDetailsScreenState();
}

class _CertificateDetailsScreenState
    extends State<CertificateDetailsScreen> {
  // ==================== DATE FORMATTER ====================

  String get formattedDate {
    final date = widget.certificate.issueDate;
    if (date == null) return "N/A";
    return "${date.day}/${date.month}/${date.year}";
  }

  // ==================== INFO ROW WIDGET ====================

  Widget _infoRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: AppColors.primary,
            size: 22,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==================== STATUS BADGE ====================

  Widget _statusBadge() {
    final verified = widget.certificate.isVerified;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: verified
            ? Colors.green.withOpacity(.10)
            : Colors.orange.withOpacity(.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            verified
                ? Icons.verified
                : Icons.error_outline,
            size: 18,
            color: verified
                ? Colors.green
                : Colors.orange,
          ),
          const SizedBox(width: 6),
          Text(
            widget.certificate.status,
            style: TextStyle(
              color: verified
                  ? Colors.green
                  : Colors.orange,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ==================== HEADER CARD ====================

  Widget _buildHeaderCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.workspace_premium,
            color: Colors.white,
            size: 60,
          ),
          const SizedBox(height: 15),
          const Text(
            "Certificate Details",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 25,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.certificate.eventTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 18),
          _statusBadge(),
        ],
      ),
    );
  }

  // ==================== CERTIFICATE NUMBER CARD ====================

  Widget _buildCertificateCard() {
    return Container(
      width: double.infinity,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Certificate Number",
            style: TextStyle(
              color: Colors.grey,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          SelectableText(
            widget.certificate.certificateNo,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ==================== USER INFORMATION CARD ====================

  Widget _buildUserInfoCard() {
    return Container(
      width: double.infinity,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "User Information",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 18),
          _infoRow(
            icon: Icons.person,
            title: "Full Name",
            value: widget.certificate.userName,
          ),
          _infoRow(
            icon: Icons.email,
            title: "Email",
            value: widget.certificate.email,
          ),
        ],
      ),
    );
  }

  // ==================== EVENT INFORMATION CARD ====================

  Widget _buildEventInfoCard() {
    return Container(
      width: double.infinity,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Event Information",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 18),
          _infoRow(
            icon: Icons.event,
            title: "Event",
            value: widget.certificate.eventTitle,
          ),
          _infoRow(
            icon: Icons.calendar_month,
            title: "Issue Date",
            value: formattedDate,
          ),
        ],
      ),
    );
  }

  // ==================== QR CODE CARD ====================

  Widget _buildQRCodeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
          const Text(
            "Certificate QR",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            height: 170,
            width: 170,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.qr_code_2,
              size: 120,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "Certificate No: ${widget.certificate.certificateNo}",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }

  // ==================== ACTION BUTTONS ====================

  Widget _buildActionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.pushNamed(
                context,
                "/certificate_preview",
                arguments: widget.certificate,
              );
            },
            icon: const Icon(Icons.visibility),
            label: const Text("Preview Certificate"),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    "PDF Download will be available in Phase 8.3",
                  ),
                ),
              );
            },
            icon: const Icon(Icons.download),
            label: const Text("Download PDF"),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    "Share feature will be available in Phase 8.4",
                  ),
                ),
              );
            },
            icon: const Icon(Icons.share),
            label: const Text("Share Certificate"),
          ),
        ),
      ],
    );
  }

  // ==================== BUILD ====================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7F8FC),
      appBar: AppBar(
        title: const Text(
          "Certificate Details",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        //  Directly return List<Widget> in actions
        actions: [
          IconButton(
            icon: const Icon(Icons.verified),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Certificate Verified"),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            _buildHeaderCard(),
            const SizedBox(height: 20),
            _buildCertificateCard(),
            const SizedBox(height: 20),
            _buildUserInfoCard(),
            const SizedBox(height: 20),
            _buildEventInfoCard(),
            const SizedBox(height: 20),
            _buildQRCodeCard(),
            const SizedBox(height: 20),
            _buildActionButtons(),
            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}