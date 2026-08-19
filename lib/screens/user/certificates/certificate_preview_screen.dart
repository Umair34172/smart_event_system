import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../models/ certificate_model.dart';
import '../../../services/certificate_html_service.dart'; // ✅ NEW IMPORT
import '../../../utils/app_colors.dart';

class CertificatePreviewScreen extends StatefulWidget {
  final CertificateModel certificate;

  const CertificatePreviewScreen({
    super.key,
    required this.certificate,
  });

  @override
  State<CertificatePreviewScreen> createState() =>
      _CertificatePreviewScreenState();
}

class _CertificatePreviewScreenState
    extends State<CertificatePreviewScreen> {
  //  USE NEW SERVICE
  final CertificateHtmlService _pdfService = CertificateHtmlService();

  String get issueDate {
    final date = widget.certificate.issueDate;
    if (date == null) {
      return "N/A";
    }
    return "${date.day}/${date.month}/${date.year}";
  }

  // ==================== CERTIFICATE BODY (EXACT DESIGN) ====================

  Widget _buildCertificateBody() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(35),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.black,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        children: [
          _buildTopBorder(),
          const SizedBox(height: 20),
          _buildCertificateTitle(),
          const SizedBox(height: 15),
          _buildDivider(),
          const SizedBox(height: 20),
          _buildPresentedTo(),
          const SizedBox(height: 12),
          _buildUserName(),
          const SizedBox(height: 15),
          _buildEventName(),
          const SizedBox(height: 12),
          _buildDescription(),
          const SizedBox(height: 25),
          _buildSignatures(),
          const SizedBox(height: 20),
          _buildAwardBadge(),
          const SizedBox(height: 15),
          _buildFooter(),
          const SizedBox(height: 10),
          _buildBottomBorder(),
        ],
      ),
    );
  }

  // ... (Rest of the widget methods remain same as before)

  // ==================== ACTION BUTTONS ====================

  Widget _buildActionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () async {
              try {
                //  USING NEW HTML SERVICE
                final file = await _pdfService.generateCertificatePdf(
                  widget.certificate,
                );
                await _pdfService.openPdf(file);

                if (!mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Certificate downloaded successfully."),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Error: ${e.toString()}"),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            icon: const Icon(Icons.download),
            label: const Text("Download PDF"),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () async {
              try {
                final file = await _pdfService.generateCertificatePdf(
                  widget.certificate,
                );
                await _pdfService.sharePdf(file);
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Error: ${e.toString()}"),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            icon: const Icon(Icons.share),
            label: const Text("Share Certificate"),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              foregroundColor: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () async {
              try {
                final file = await _pdfService.generateCertificatePdf(
                  widget.certificate,
                );
                await _pdfService.printPdf(file);
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Error: ${e.toString()}"),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            icon: const Icon(Icons.print),
            label: const Text("Print Certificate"),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              foregroundColor: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }

  // ==================== MAIN BUILD ====================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7F8FC),
      appBar: AppBar(
        title: const Text(
          "Certificate Preview",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.verified),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Certificate Verified Successfully"),
                  backgroundColor: Colors.green,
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
            _buildCertificateBody(),
            const SizedBox(height: 16),
            _buildQRCodeSection(),
            const SizedBox(height: 20),
            _buildActionButtons(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ==================== HELPER WIDGETS ====================

  Widget _buildTopBorder() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(width: 80, height: 2, color: Colors.black),
        const SizedBox(width: 10),
        Container(width: 8, height: 8, color: Colors.black),
        const SizedBox(width: 10),
        Container(width: 80, height: 2, color: Colors.black),
        const SizedBox(width: 10),
        Container(width: 8, height: 8, color: Colors.black),
        const SizedBox(width: 10),
        Container(width: 80, height: 2, color: Colors.black),
      ],
    );
  }

  Widget _buildCertificateTitle() {
    return const Column(
      children: [
        Text(
          "CERTIFICATE",
          style: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.bold,
            letterSpacing: 10,
          ),
        ),
        SizedBox(height: 5),
        Text(
          "OF APPRECIATION",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: 6,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(width: 50, height: 2, color: Colors.black),
        const SizedBox(width: 8),
        Container(width: 6, height: 6, color: Colors.black),
        const SizedBox(width: 8),
        Container(width: 50, height: 2, color: Colors.black),
      ],
    );
  }

  Widget _buildPresentedTo() {
    return const Text(
      "THIS CERTIFICATE IS PROUDLY PRESENTED TO",
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        letterSpacing: 2,
      ),
    );
  }

  Widget _buildUserName() {
    return Text(
      widget.certificate.userName,
      style: const TextStyle(
        fontSize: 36,
        fontWeight: FontWeight.bold,
        letterSpacing: 2,
      ),
    );
  }

  Widget _buildEventName() {
    return Text(
      widget.certificate.eventTitle,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildDescription() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Text(
        "Lorem ipsum dolor sit amet adipiscing nonummy nibh euismod tincidunt ut laoreet dolore magna aliquam erat volutpat. Ut wisi enim ad minim veniam, quis nostrud exerci tation ullamcorper suscipit lobortis nisl ut aliquip ex ea commodo consequat.",
        style: TextStyle(
          fontSize: 12,
          height: 1.8,
          color: Colors.grey.shade700,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildSignatures() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Column(
          children: [
            Container(width: 140, height: 1.5, color: Colors.black),
            const SizedBox(height: 8),
            const Text(
              "Lorem Ipsum",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const Text(
              "MANAGER",
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
        Column(
          children: [
            Container(width: 140, height: 1.5, color: Colors.black),
            const SizedBox(height: 8),
            const Text(
              "Dolor Sit Amet",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const Text(
              "DIRECTOR",
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAwardBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black, width: 1.5),
      ),
      child: const Column(
        children: [
          Text(
            "BEST",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 3,
            ),
          ),
          Text(
            "2021",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 3,
            ),
          ),
          Text(
            "AWARD",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Issued on $issueDate",
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          "Iqra University Event Management System",
          style: TextStyle(fontSize: 10, letterSpacing: 1),
        ),
      ],
    );
  }

  Widget _buildBottomBorder() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(width: 50, height: 2, color: Colors.black),
        const SizedBox(width: 8),
        Container(width: 6, height: 6, color: Colors.black),
        const SizedBox(width: 8),
        Container(width: 50, height: 2, color: Colors.black),
      ],
    );
  }

  Widget _buildQRCodeSection() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 80,
            width: 80,
            padding: const EdgeInsets.all(4),
            child: QrImageView(
              data: widget.certificate.certificateNo,
              version: QrVersions.auto,
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Verify Certificate",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                widget.certificate.certificateNo,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.green.shade300, width: 1),
                ),
                child: const Text(
                  "✓ Verified",
                  style: TextStyle(
                    color: Colors.green,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}