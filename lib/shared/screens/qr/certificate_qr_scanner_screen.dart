import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../models/ certificate_model.dart';
import '../../../services/certificate_service.dart';
import '../../../utils/app_colors.dart';

class CertificateQRScannerScreen extends StatefulWidget {
  const CertificateQRScannerScreen({super.key});

  @override
  State<CertificateQRScannerScreen> createState() =>
      _CertificateQRScannerScreenState();
}

class _CertificateQRScannerScreenState
    extends State<CertificateQRScannerScreen> {
  final MobileScannerController controller =
  MobileScannerController();

  final CertificateService _certificateService = CertificateService();

  bool _isScanned = false;

  @override
  void initState() {
    super.initState();
    _isScanned = false;
    controller.start();
  }

  @override
  void dispose() {
    controller.stop();
    controller.dispose();
    super.dispose();
  }

  // ==================== VERIFY CERTIFICATE ====================

  Future<void> _verifyCertificate(String certificateNo) async {
    // Show Loading Dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      final CertificateModel? certificate =
      await _certificateService.verifyCertificate(
        certificateNo,
      );

      if (!mounted) return;

      // Close Loading Dialog
      Navigator.pop(context);

      if (certificate == null) {
        Navigator.pushReplacementNamed(
          context,
          "/invalid_certificate",
        );
        return;
      }

      Navigator.pushReplacementNamed(
        context,
        "/certificate_verify_result",
        arguments: certificate,
      );

    } catch (e) {
      if (!mounted) return;

      // Close Loading Dialog
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red,
        ),
      );

      setState(() {
        _isScanned = false;
      });
    }
  }

  // ==================== BUILD ====================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        title: const Text(
          "Scan Certificate QR",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),

      body: MobileScanner(
        controller: controller,
        onDetect: (capture) {
          if (_isScanned) return;

          final barcode = capture.barcodes.first;
          final code = barcode.rawValue;

          if (code == null) return;

          setState(() {
            _isScanned = true;
          });

          _verifyCertificate(code);
        },
      ),
    );
  }
}