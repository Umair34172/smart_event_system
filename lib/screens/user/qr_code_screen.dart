import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'dart:convert';

import '../../models/event_model.dart';
import '../../services/registration_service.dart';
import '../../utils/app_colors.dart';

class QRCodeScreen extends StatefulWidget {
  final EventModel event;

  const QRCodeScreen({
    super.key,
    required this.event,
  });

  @override
  State<QRCodeScreen> createState() => _QRCodeScreenState();
}

class _QRCodeScreenState extends State<QRCodeScreen> {
  final RegistrationService _registrationService = RegistrationService();
  bool _canShowQR = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkRegistration();
  }

  Future<void> _checkRegistration() async {
    final status = await _registrationService.canShowQR(widget.event.id);
    if (mounted) {
      setState(() {
        _canShowQR = status;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xffF7F8FC),
        appBar: AppBar(
          title: const Text(
            "Event QR Code",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (!_canShowQR) {
      return Scaffold(
        backgroundColor: const Color(0xffF7F8FC),
        appBar: AppBar(
          title: const Text(
            "Access Denied",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.lock,
                size: 80,
                color: Colors.red,
              ),
              const SizedBox(height: 20),
              const Text(
                "You are not registered for this event.",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Please register first to view your QR Code.",
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                child: const Text("Go Back"),
              ),
            ],
          ),
        ),
      );
    }

    // JSON QR Data (with issuedAt)
    final Map<String, dynamic> qrDataMap = {
      "eventId": widget.event.id,
      "eventTitle": widget.event.title,
      "eventDate": widget.event.date,
      "eventVenue": widget.event.venue,  //  Add this
      "uid": user?.uid ?? '',
      "name": user?.displayName ?? user?.email?.split('@')[0] ?? 'User',
      "email": user?.email ?? "",
      "issuedAt": DateTime.now().millisecondsSinceEpoch,
    };

    final String qrData = jsonEncode(qrDataMap);

    return Scaffold(
      backgroundColor: const Color(0xffF7F8FC),
      appBar: AppBar(
        title: const Text(
          "Event QR Code",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),

            // User Name
            Text(
              user?.displayName ?? user?.email?.split('@')[0] ?? 'User',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 4),

            // University Name
            const Text(
              "Iqra University Islamabad Campus",
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 8),

            // Verified Icon
            const Icon(
              Icons.verified,
              color: Colors.green,
              size: 70,
            ),

            const SizedBox(height: 15),

            // Event Title
            Text(
              widget.event.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            // Event Category (if available - safely check)
            if (widget.event.category != null && widget.event.category!.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  //  withOpacity → withAlpha
                  color: AppColors.primary.withAlpha(25),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  widget.event.category!,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

            const SizedBox(height: 8),

            //  Event Date
            Text(
              widget.event.date,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 5),

            // Event Venue
            Text(
              widget.event.venue,
              style: const TextStyle(
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 30),

            // QR Code Card
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: QrImageView(
                  data: qrData,
                  version: QrVersions.auto,
                  size: 250,
                  backgroundColor: Colors.white,
                ),
              ),
            ),

            const SizedBox(height: 25),

            // Info Box
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                // withOpacity → withAlpha
                color: AppColors.primary.withAlpha(20),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: AppColors.primary,
                  ),
                  SizedBox(height: 10),
                  Text(
                    "Show this QR Code to the Event Organizer for attendance verification.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Registration Date
            Text(
              "Registered on: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}",
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}