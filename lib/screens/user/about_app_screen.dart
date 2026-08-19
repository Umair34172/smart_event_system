import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';

class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  Widget buildInfoTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withAlpha(25),
          child: Icon(
            icon,
            color: AppColors.primary,
          ),
        ),
        title: Text(title),
        subtitle: Text(value),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text("About App"),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),

        children: [

          const SizedBox(height: 10),

          Center(
            child: CircleAvatar(
              radius: 55,
              backgroundColor: AppColors.primary,
              child: const Icon(
                Icons.event_available,
                size: 55,
                color: Colors.white,
              ),
            ),
          ),

          const SizedBox(height: 20),

          const Center(
            child: Text(
              "Smart Event Management",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 6),

          const Center(
            child: Text(
              "Version 1.0.0",
              style: TextStyle(
                color: Colors.grey,
              ),
            ),
          ),

          const SizedBox(height: 30),

          const Text(
            "Smart Event Management System is a Final Year Project developed using Flutter and Firebase. The application allows users to register for events, generate QR codes, verify attendance, and download participation certificates.",
            style: TextStyle(
              fontSize: 16,
              height: 1.6,
            ),
            textAlign: TextAlign.justify,
          ),

          const SizedBox(height: 30),

          // ==================== INFORMATION TILES ====================

          buildInfoTile(
            icon: Icons.person,
            title: "Developed By",
            value: "Muhammad Umair",
          ),

          buildInfoTile(
            icon: Icons.school,
            title: "University",
            value: "Iqra University Islamabad Campus",
          ),

          buildInfoTile(
            icon: Icons.computer,
            title: "Degree",
            value: "BS Computer Science",
          ),

          buildInfoTile(
            icon: Icons.code,
            title: "Technology Stack",
            value: "Flutter • Dart • Firebase",
          ),

          buildInfoTile(
            icon: Icons.link,
            title: "GitHub",
            value: "github.com/Umair34172",
          ),

          buildInfoTile(
            icon: Icons.work,
            title: "LinkedIn",
            value: "linkedin.com/in/muhammad-umair-985248253",
          ),

          const SizedBox(height: 25),

          const Divider(),

          const SizedBox(height: 15),

          const Center(
            child: Text(
              "Smart Event Management System",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
          ),

          const SizedBox(height: 8),

          const Center(
            child: Text(
              "© 2026 Muhammad Umair\nAll Rights Reserved.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
              ),
            ),
          ),

          const SizedBox(height: 15),

          const Center(
            child: Text(
              "Made with ❤️ in Pakistan",
              style: TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(height: 25),
        ],
      ),
    );
  }
}