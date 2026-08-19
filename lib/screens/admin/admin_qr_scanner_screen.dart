import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../services/attendance_service.dart';
import '../../utils/app_colors.dart';

class AdminQRScannerScreen extends StatefulWidget {
  const AdminQRScannerScreen({super.key});

  @override
  State<AdminQRScannerScreen> createState() =>
      _AdminQRScannerScreenState();
}

class _AdminQRScannerScreenState
    extends State<AdminQRScannerScreen> {
  final MobileScannerController _controller =
  MobileScannerController();

  final AttendanceService _attendanceService =
  AttendanceService();

  bool _isScanned = false;
  bool _isVerifying = false;
  bool _isRegistered = false;
  bool _isAlreadyMarked = false;
  bool _attendanceSaved = false;
  bool _isExpired = false;
  bool _isWrongEvent = false;
  Map<String, dynamic>? _scannedData;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _resetScanner() {
    setState(() {
      _isScanned = false;
      _isVerifying = false;
      _isRegistered = false;
      _isAlreadyMarked = false;
      _attendanceSaved = false;
      _isExpired = false;
      _isWrongEvent = false;
      _scannedData = null;
    });
    _controller.start();
  }

  // Success Dialog
  void _showSuccessDialog(String name, String eventTitle) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: const [
            Icon(Icons.check_circle, color: Colors.green, size: 30),
            SizedBox(width: 10),
            Text(
              "Attendance Marked",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("👤 Name: $name"),
            Text("📅 Event: $eventTitle"),
            const SizedBox(height: 10),
            const Text(
              "Attendance saved successfully!",
              style: TextStyle(color: Colors.green),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _resetScanner();
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  // Already Present Dialog
  void _showAlreadyPresentDialog(String name) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: const [
            Icon(Icons.warning, color: Colors.orange, size: 30),
            SizedBox(width: 10),
            Text(
              "Already Present",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("👤 Name: $name"),
            const SizedBox(height: 10),
            const Text(
              "⚠️ This user has already been marked present.",
              style: TextStyle(color: Colors.orange),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _resetScanner();
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  // Invalid QR Dialog
  void _showInvalidQRDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: const [
            Icon(Icons.error, color: Colors.red, size: 30),
            SizedBox(width: 10),
            Text(
              "Invalid QR",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _resetScanner();
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7F8FC),

      appBar: AppBar(
        title: const Text(
          "QR Attendance",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),

      body: Column(
        children: [
          // ==================== CAMERA ====================

          Expanded(
            flex: 4,
            child: Stack(
              children: [
                MobileScanner(
                  controller: _controller,
                  onDetect: (capture) async {
                    if (_isScanned || _isVerifying) return;

                    final barcode = capture.barcodes.first;
                    final value = barcode.rawValue;

                    if (value == null) return;

                    setState(() {
                      _isVerifying = true;
                    });

                    try {
                      final decoded = jsonDecode(value);

                      final eventId = decoded["eventId"];
                      final uid = decoded["uid"];
                      final name = decoded["name"] ?? "Unknown";
                      final issuedAt = decoded["issuedAt"];

                      if (eventId == null || uid == null) {
                        throw Exception("Invalid QR data");
                      }

                      //  QR Expiry Check (24 hours)
                      if (issuedAt != null) {
                        final issuedTime =
                        DateTime.fromMillisecondsSinceEpoch(issuedAt);
                        final now = DateTime.now();

                        if (now.difference(issuedTime).inHours > 24) {
                          setState(() {
                            _isVerifying = false;
                            _isScanned = true;
                            _isExpired = true;
                            _scannedData = decoded;
                          });

                          _showInvalidQRDialog(
                            "This QR Code has expired.\nPlease generate a new QR Code.",
                          );
                          return;
                        }
                      }

                      // Wrong Event Protection
                      // Note: For now we skip this as we don't pass eventId to scanner
                      // Add when implementing event-specific scanner

                      // Step 1: Verify Registration
                      final registered = await _attendanceService.verifyRegistration(
                        eventId: eventId,
                        uid: uid,
                      );

                      if (!mounted) return;

                      if (!registered) {
                        setState(() {
                          _isVerifying = false;
                          _isScanned = true;
                          _isRegistered = false;
                          _scannedData = decoded;
                        });

                        _showInvalidQRDialog(
                          "User is not registered for this event.",
                        );
                        return;
                      }

                      //  Step 2: Check if already marked
                      final alreadyMarked =
                      await _attendanceService.isAttendanceMarked(
                        eventId: eventId,
                        uid: uid,
                      );

                      if (alreadyMarked) {
                        setState(() {
                          _isVerifying = false;
                          _isScanned = true;
                          _isRegistered = true;
                          _isAlreadyMarked = true;
                          _scannedData = decoded;
                        });

                        _showAlreadyPresentDialog(name);
                        return;
                      }

                      // Step 3: Get user data from Firestore
                      final userData = await _attendanceService.getRegistrationData(
                        eventId: eventId,
                        uid: uid,
                      );

                      //   Save Attendance with eventTitle and eventDate
                      //  Save Attendance with full event data
                      final saved = await _attendanceService.markAttendance(
                        eventId: eventId,
                        eventTitle: decoded["eventTitle"] ?? "Unknown Event",
                        eventDate: decoded["eventDate"] ?? "Unknown Date",
                        eventVenue: decoded["eventVenue"] ?? "Unknown Venue",
                        uid: uid,
                        name: userData?["name"] ?? name,
                        email: userData?["email"] ?? "",
                        phone: userData?["phone"] ?? "",
                      );

                      if (!mounted) return;

                      if (saved) {
                        setState(() {
                          _scannedData = decoded;
                          _isScanned = true;
                          _isVerifying = false;
                          _isRegistered = true;
                          _isAlreadyMarked = false;
                          _attendanceSaved = true;
                        });

                        _showSuccessDialog(
                          name,
                          decoded["eventTitle"] ?? "Event",
                        );
                      } else {
                        setState(() {
                          _isVerifying = false;
                        });
                        _showInvalidQRDialog(
                          "Failed to save attendance.\nPlease try again.",
                        );
                      }
                    } catch (e) {
                      if (!mounted) return;
                      setState(() {
                        _isVerifying = false;
                      });
                      _showInvalidQRDialog(
                        "Invalid QR Code.\nPlease scan a valid QR Code.",
                      );
                    }
                  },
                ),

                // Loading Overlay
                if (_isVerifying)
                  Container(
                    color: Colors.black.withOpacity(0.5),
                    child: const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(
                            color: Colors.white,
                          ),
                          SizedBox(height: 20),
                          Text(
                            "Verifying QR...",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // ==================== INFORMATION CARD ====================

          Expanded(
            flex: 3,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(25),
                  topRight: Radius.circular(25),
                ),
              ),
              child: _scannedData == null
                  ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.qr_code_scanner,
                      size: 60,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 15),
                    Text(
                      "Waiting for QR Scan...",
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Point your camera at a QR Code",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              )
                  : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status Header
                    Row(
                      children: [
                        Icon(
                          _attendanceSaved
                              ? Icons.check_circle
                              : _isAlreadyMarked
                              ? Icons.warning
                              : _isRegistered
                              ? Icons.check_circle
                              : _isExpired
                              ? Icons.timer_off
                              : Icons.error,
                          color: _attendanceSaved
                              ? Colors.green
                              : _isAlreadyMarked
                              ? Colors.orange
                              : _isRegistered
                              ? Colors.green
                              : Colors.red,
                          size: 30,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          _attendanceSaved
                              ? "Attendance Marked ✅"
                              : _isAlreadyMarked
                              ? "Already Present ⚠️"
                              : _isRegistered
                              ? "Registration Verified ✅"
                              : _isExpired
                              ? "QR Expired ⏰"
                              : "Invalid Registration ❌",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: _attendanceSaved
                                ? Colors.green
                                : _isAlreadyMarked
                                ? Colors.orange
                                : _isRegistered
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    // User Name
                    _buildInfoRow(
                      Icons.person,
                      "User",
                      _scannedData!["name"] ?? "Unknown",
                    ),

                    const SizedBox(height: 15),

                    // User Email
                    _buildInfoRow(
                      Icons.email,
                      "Email",
                      _scannedData!["email"] ?? "N/A",
                    ),

                    const SizedBox(height: 15),

                    //  User UID
                    _buildInfoRow(
                      Icons.fingerprint,
                      "UID",
                      _scannedData!["uid"] ?? "N/A",
                    ),

                    const SizedBox(height: 15),

                    //  Event Title
                    _buildInfoRow(
                      Icons.event,
                      "Event",
                      _scannedData!["eventTitle"] ?? "Unknown",
                    ),

                    const SizedBox(height: 15),

                    //  Event Date
                    _buildInfoRow(
                      Icons.calendar_today,
                      "Event Date",
                      _scannedData!["eventDate"] ?? "Unknown",
                    ),

                    const SizedBox(height: 15),

                    // Event Venue
                    _buildInfoRow(
                      Icons.location_on,
                      "Event Venue",
                      _scannedData!["eventVenue"] ?? "Unknown",
                    ),



                    const SizedBox(height: 15),

                    // Event ID
                    _buildInfoRow(
                      Icons.qr_code,
                      "Event ID",
                      _scannedData!["eventId"] ?? "N/A",
                    ),

                    const SizedBox(height: 15),

                    // Issued At (Timestamp)
                    if (_scannedData!["issuedAt"] != null)
                      _buildInfoRow(
                        Icons.access_time,
                        "Issued At",
                        DateTime.fromMillisecondsSinceEpoch(
                          _scannedData!["issuedAt"],
                        ).toString().split('.').first,
                      ),

                    const SizedBox(height: 25),

                    // Scan Again Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _resetScanner,
                        icon: const Icon(Icons.refresh),
                        label: const Text(
                          "Scan Again",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== HELPER WIDGET ====================

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20,
          color: AppColors.primary,
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}