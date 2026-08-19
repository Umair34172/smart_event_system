import 'package:flutter/material.dart';

import '../../../models/ certificate_model.dart';
import '../../../utils/app_colors.dart';

class CertificateVerifyResultScreen extends StatelessWidget {
  final CertificateModel certificate;

  const CertificateVerifyResultScreen({
    super.key,
    required this.certificate,
  });

  // ==================== VERIFIED HEADER ====================

  Widget _buildVerifiedHeader() {
    return Column(
      children: [
        const CircleAvatar(
          radius: 45,
          backgroundColor: Colors.green,
          child: Icon(
            Icons.verified,
            color: Colors.white,
            size: 55,
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          "Certificate Verified",
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "This certificate is authentic.",
          style: TextStyle(
            color: Colors.grey.shade700,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  // ==================== INFO TILE ====================

  Widget _infoTile(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  // ==================== CERTIFICATE CARD ====================

  Widget _buildCertificateCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        children: [
          _infoTile(
            "Certificate No",
            certificate.certificateNo,
          ),
          _infoTile(
            "Name",
            certificate.userName,
          ),
          _infoTile(
            "Email",
            certificate.email,
          ),
          _infoTile(
            "Event",
            certificate.eventTitle,
          ),
          _infoTile(
            "Status",
            certificate.status,
          ),
          _infoTile(
            "Issue Date",
            certificate.issueDate == null
                ? "N/A"
                : "${certificate.issueDate!.day}/${certificate.issueDate!.month}/${certificate.issueDate!.year}",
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
        title: const Text("Verification Result"),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildVerifiedHeader(),
            const SizedBox(height: 30),
            _buildCertificateCard(),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.security,
                    color: Colors.green,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Verified by Iqra University Event Management System.",
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}